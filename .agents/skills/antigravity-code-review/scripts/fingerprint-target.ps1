[CmdletBinding()]
param(
    [string]$Repository,
    [string]$Base,
    [string]$Head = 'WORKING_TREE',
    [switch]$Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

class ByteArrayComparer : System.Collections.Generic.IComparer[byte[]] {
    [int] Compare([byte[]]$Left, [byte[]]$Right) {
        $sharedLength = [Math]::Min($Left.Length, $Right.Length)
        for ($index = 0; $index -lt $sharedLength; $index++) {
            if ($Left[$index] -lt $Right[$index]) { return -1 }
            if ($Left[$index] -gt $Right[$index]) { return 1 }
        }
        return $Left.Length.CompareTo($Right.Length)
    }
}

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false, $true)
$IsWindowsPlatform = [System.IO.Path]::DirectorySeparatorChar -eq '\'

function Show-Usage {
    @'
Usage:
  fingerprint-target.ps1 -Repository PATH -Base REF [-Head WORKING_TREE|REF]

Print the canonical git-review-target-v1 fingerprint for a working tree or
commit range. The command is read-only and includes tracked changes plus
untracked file paths, Git modes, and contents for WORKING_TREE targets.
Dirty initialized submodules are rejected because their nested worktree state
cannot be represented canonically by the parent repository diff.
'@ | Write-Host
}

function ConvertTo-NativeArgument {
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string]$Argument)

    if ($Argument.Length -gt 0 -and $Argument -notmatch '[\s"]') {
        return $Argument
    }

    $builder = New-Object System.Text.StringBuilder
    [void]$builder.Append('"')
    $backslashes = 0
    foreach ($character in $Argument.ToCharArray()) {
        if ($character -eq '\') {
            $backslashes++
            continue
        }
        if ($character -eq '"') {
            [void]$builder.Append(('\' * (($backslashes * 2) + 1)))
            [void]$builder.Append('"')
            $backslashes = 0
            continue
        }
        if ($backslashes -gt 0) {
            [void]$builder.Append(('\' * $backslashes))
            $backslashes = 0
        }
        [void]$builder.Append($character)
    }
    if ($backslashes -gt 0) {
        [void]$builder.Append(('\' * ($backslashes * 2)))
    }
    [void]$builder.Append('"')
    return $builder.ToString()
}

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)][string[]]$Arguments,
        [AllowEmptyCollection()][byte[]]$StandardInputBytes,
        [switch]$AllowFailure
    )

    $quotedArguments = @($Arguments | ForEach-Object { ConvertTo-NativeArgument -Argument $_ })
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = 'git'
    $startInfo.Arguments = [string]::Join(' ', $quotedArguments)
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardInput = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $startInfo
    [void]$process.Start()

    $stdout = New-Object System.IO.MemoryStream
    $stdoutTask = $process.StandardOutput.BaseStream.CopyToAsync($stdout)
    $stderrTask = $process.StandardError.ReadToEndAsync()
    if ($null -ne $StandardInputBytes -and $StandardInputBytes.Length -gt 0) {
        [void]$process.StandardInput.BaseStream.Write($StandardInputBytes, 0, $StandardInputBytes.Length)
    }
    [void]$process.StandardInput.Close()
    [void]$process.WaitForExit()
    [void]$stdoutTask.GetAwaiter().GetResult()
    $stderr = $stderrTask.GetAwaiter().GetResult()
    $exitCode = $process.ExitCode
    $stdoutBytes = $stdout.ToArray()
    [void]$stdout.Dispose()
    [void]$process.Dispose()

    if ($exitCode -ne 0 -and -not $AllowFailure) {
        $display = [string]::Join(' ', $quotedArguments)
        throw "git $display failed with exit code ${exitCode}: $($stderr.Trim())"
    }
    $response = [pscustomobject]@{
        ExitCode = $exitCode
        Stdout = $stdoutBytes
        Stderr = $stderr
    }
    return $response
}

function Get-GitText {
    param([Parameter(Mandatory = $true)][string[]]$Arguments)

    $result = Invoke-Git -Arguments $Arguments
    return $Utf8NoBom.GetString($result.Stdout).TrimEnd([char[]]"`r`n")
}

function Get-NormalizedExistingPath {
    param([Parameter(Mandatory = $true)][string]$Path)

    $resolved = (Resolve-Path -LiteralPath $Path).Path
    $full = [System.IO.Path]::GetFullPath($resolved)
    $root = [System.IO.Path]::GetPathRoot($full)
    if ($full.Length -gt $root.Length) {
        $full = $full.TrimEnd([char[]]'\/')
    }
    return $full
}

function Get-NullSeparatedRecords {
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][byte[]]$Bytes)

    $records = New-Object 'System.Collections.Generic.List[byte[]]'
    $start = 0
    for ($index = 0; $index -lt $Bytes.Length; $index++) {
        if ($Bytes[$index] -ne 0) { continue }
        $length = $index - $start
        if ($length -gt 0) {
            $record = New-Object byte[] $length
            [System.Array]::Copy($Bytes, $start, $record, 0, $length)
            $records.Add($record)
        }
        $start = $index + 1
    }
    return ,$records
}

function Get-SubmodulePaths {
    param([Parameter(Mandatory = $true)][string]$RepositoryRoot)

    $modulesFile = Join-Path $RepositoryRoot '.gitmodules'
    if (-not (Test-Path -LiteralPath $modulesFile -PathType Leaf)) {
        return @()
    }
    $result = Invoke-Git -Arguments @(
        '-C', $RepositoryRoot, 'config', '-z', '--file', $modulesFile,
        '--get-regexp', '^submodule\..*\.path$'
    ) -AllowFailure
    if ($result.ExitCode -eq 1) { return @() }
    if ($result.ExitCode -ne 0) {
        throw "Unable to read submodule paths: $($result.Stderr.Trim())"
    }

    $paths = New-Object System.Collections.Generic.List[string]
    foreach ($recordBytes in (Get-NullSeparatedRecords -Bytes $result.Stdout)) {
        $record = $Utf8NoBom.GetString($recordBytes)
        $separator = $record.IndexOf("`n")
        if ($separator -lt 0) {
            $separator = $record.IndexOf(' ')
        }
        if ($separator -ge 0 -and $separator + 1 -lt $record.Length) {
            $paths.Add($record.Substring($separator + 1))
        }
    }
    return $paths
}

function Find-DirtySubmodules {
    param(
        [Parameter(Mandatory = $true)][string]$RepositoryRoot,
        [string]$DisplayPrefix = ''
    )

    $dirty = New-Object System.Collections.Generic.List[string]
    foreach ($relativePath in (Get-SubmodulePaths -RepositoryRoot $RepositoryRoot)) {
        $submoduleRoot = Join-Path $RepositoryRoot $relativePath
        if (-not (Test-Path -LiteralPath $submoduleRoot -PathType Container)) { continue }
        $probe = Invoke-Git -Arguments @('-C', $submoduleRoot, 'rev-parse', '--show-toplevel') -AllowFailure
        if ($probe.ExitCode -ne 0) { continue }

        $displayPath = if ([string]::IsNullOrEmpty($DisplayPrefix)) {
            $relativePath
        }
        else {
            "$DisplayPrefix/$relativePath"
        }
        $status = Invoke-Git -Arguments @(
            '-c', 'core.fsmonitor=false', '-C', $submoduleRoot, 'status',
            '--porcelain=v1', '--untracked-files=all', '--ignore-submodules=none'
        )
        if ($status.Stdout.Length -gt 0) {
            $dirty.Add($displayPath)
            continue
        }
        foreach ($nested in (Find-DirtySubmodules -RepositoryRoot $submoduleRoot -DisplayPrefix $displayPath)) {
            $dirty.Add($nested)
        }
    }
    return $dirty
}

function Add-Bytes {
    param(
        [Parameter(Mandatory = $true)][System.IO.Stream]$Stream,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][byte[]]$Bytes
    )

    if ($Bytes.Length -gt 0) {
        $Stream.Write($Bytes, 0, $Bytes.Length)
    }
}

function Add-Utf8Text {
    param(
        [Parameter(Mandatory = $true)][System.IO.Stream]$Stream,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Text
    )

    Add-Bytes -Stream $Stream -Bytes $Utf8NoBom.GetBytes($Text)
}

function Get-UntrackedMode {
    param([Parameter(Mandatory = $true)][string]$Path)

    $item = Get-Item -LiteralPath $Path -Force
    if ($item.PSObject.Properties.Name -contains 'LinkType' -and
        $item.LinkType -eq 'SymbolicLink') {
        return '120000'
    }
    if ($IsWindowsPlatform) { return '100644' }

    $unixModeMethod = @(
        [System.IO.File].GetMethods() |
            Where-Object { $_.Name -eq 'GetUnixFileMode' -and $_.GetParameters().Count -eq 1 }
    ) | Select-Object -First 1
    if ($null -ne $unixModeMethod) {
        $unixMode = $unixModeMethod.Invoke($null, @($Path)).ToString()
        if ($unixMode -match '(User|Group|Other)Execute') { return '100755' }
    }
    return '100644'
}

function Get-SymbolicLinkTargetBytes {
    param([Parameter(Mandatory = $true)][string]$Path)

    $item = Get-Item -LiteralPath $Path -Force
    if (-not ($item.PSObject.Properties.Name -contains 'Target')) {
        throw "Unable to read symbolic link target: $Path"
    }
    $targets = @($item.Target)
    if ($targets.Count -ne 1) {
        throw "Unable to identify one symbolic link target: $Path"
    }
    return $Utf8NoBom.GetBytes([string]$targets[0])
}

if ($Help) {
    Show-Usage
    exit 0
}
if ([string]::IsNullOrWhiteSpace($Repository)) {
    [Console]::Error.WriteLine('-Repository is required')
    exit 1
}
if ([string]::IsNullOrWhiteSpace($Base)) {
    [Console]::Error.WriteLine('-Base is required')
    exit 1
}
if (-not (Test-Path -LiteralPath $Repository -PathType Container)) {
    [Console]::Error.WriteLine("Repository directory does not exist: $Repository")
    exit 1
}

try {
    $repositoryPath = Get-NormalizedExistingPath -Path $Repository
    $repositoryPrefix = Get-GitText -Arguments @(
        '-C', $repositoryPath, 'rev-parse', '--show-prefix'
    )
    $repositoryRoot = Get-NormalizedExistingPath -Path (
        Get-GitText -Arguments @('-C', $repositoryPath, 'rev-parse', '--show-toplevel')
    )
    if (-not [string]::IsNullOrEmpty($repositoryPrefix)) {
        throw "-Repository must be the repository root: $repositoryRoot"
    }

    $baseSha = Get-GitText -Arguments @(
        '-C', $repositoryRoot, 'rev-parse', '--verify', "${Base}^{commit}"
    )
    if ($Head -eq 'WORKING_TREE') {
        $headMarker = 'WORKING_TREE'
        $dirtySubmodules = @(Find-DirtySubmodules -RepositoryRoot $repositoryRoot)
        if ($dirtySubmodules.Count -gt 0) {
            throw "Dirty submodules are not supported for WORKING_TREE fingerprints:`n$($dirtySubmodules -join "`n")"
        }
    }
    else {
        $headMarker = Get-GitText -Arguments @(
            '-C', $repositoryRoot, 'rev-parse', '--verify', "${Head}^{commit}"
        )
    }

    $fingerprintStream = New-Object System.IO.MemoryStream
    Add-Utf8Text -Stream $fingerprintStream -Text "git-review-target-v1`0base`0$baseSha`0head`0$headMarker`0"
    if ($headMarker -eq 'WORKING_TREE') {
        $diff = Invoke-Git -Arguments @(
            '-c', 'core.filemode=true', '-C', $repositoryRoot, 'diff',
            '--no-ext-diff', '--no-textconv', '--binary', '--full-index', $baseSha, '--'
        )
        Add-Bytes -Stream $fingerprintStream -Bytes $diff.Stdout

        $untrackedResult = Invoke-Git -Arguments @(
            '-C', $repositoryRoot, 'ls-files', '--others', '--exclude-standard', '-z'
        )
        [byte[][]]$untrackedRecords = (Get-NullSeparatedRecords -Bytes $untrackedResult.Stdout).ToArray()
        [System.Array]::Sort($untrackedRecords, [ByteArrayComparer]::new())
        foreach ($fileNameBytes in $untrackedRecords) {
            $fileName = $Utf8NoBom.GetString($fileNameBytes)
            $fullPath = Join-Path $repositoryRoot $fileName
            $fileMode = Get-UntrackedMode -Path $fullPath
            if ($fileMode -eq '120000') {
                $fileHashResult = Invoke-Git -Arguments @('hash-object', '--stdin') `
                    -StandardInputBytes (Get-SymbolicLinkTargetBytes -Path $fullPath)
                $fileHash = $Utf8NoBom.GetString($fileHashResult.Stdout).TrimEnd([char[]]"`r`n")
            }
            else {
                $fileHash = Get-GitText -Arguments @(
                    '-C', $repositoryRoot, 'hash-object', '--no-filters', '--', $fileName
                )
            }
            Add-Utf8Text -Stream $fingerprintStream -Text "untracked`0"
            Add-Bytes -Stream $fingerprintStream -Bytes $fileNameBytes
            Add-Utf8Text -Stream $fingerprintStream -Text "`0$fileMode`0$fileHash`0"
        }
    }
    else {
        $diff = Invoke-Git -Arguments @(
            '-C', $repositoryRoot, 'diff', '--no-ext-diff', '--no-textconv',
            '--binary', '--full-index', $baseSha, $headMarker, '--'
        )
        Add-Bytes -Stream $fingerprintStream -Bytes $diff.Stdout
    }

    $fingerprintBytes = $fingerprintStream.ToArray()
    $fingerprintStream.Dispose()
    $fingerprintResult = Invoke-Git -Arguments @('hash-object', '--stdin') `
        -StandardInputBytes $fingerprintBytes
    $fingerprint = $Utf8NoBom.GetString($fingerprintResult.Stdout).TrimEnd([char[]]"`r`n")
    Write-Output $fingerprint
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    [Console]::Error.WriteLine($_.InvocationInfo.PositionMessage)
    exit 1
}
