[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$PowerShellFingerprint = Join-Path $Root '.agents/skills/antigravity-code-review/scripts/fingerprint-target.ps1'
$BashFingerprint = Join-Path $Root '.agents/skills/antigravity-code-review/scripts/fingerprint-target.sh'
$Temp = Join-Path ([System.IO.Path]::GetTempPath()) ('fingerprint-pwsh-test-' + [guid]::NewGuid().ToString('N'))
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Assert-True {
    param(
        [Parameter(Mandatory = $true)][bool]$Condition,
        [Parameter(Mandatory = $true)][string]$Message
    )

    if (-not $Condition) { throw $Message }
}

function Write-TestFile {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$Content
    )

    [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
}

function Invoke-GitCommand {
    param([Parameter(Mandatory = $true)][string[]]$GitArguments)

    $output = @(& git @GitArguments 2>&1)
    if ($LASTEXITCODE -ne 0) {
        throw "git $($GitArguments -join ' ') failed: $($output -join [Environment]::NewLine)"
    }
    return $output
}

function Get-PowerShellFingerprint {
    param(
        [Parameter(Mandatory = $true)][string]$Repository,
        [Parameter(Mandatory = $true)][string]$Base,
        [string]$Head = 'WORKING_TREE'
    )

    $output = @(& $PowerShellFingerprint -Repository $Repository -Base $Base -Head $Head 2>&1)
    if ($LASTEXITCODE -ne 0) {
        throw "PowerShell fingerprint failed: $($output -join [Environment]::NewLine)"
    }
    return [string]$output[-1]
}

function Get-BashFingerprint {
    param(
        [Parameter(Mandatory = $true)][string]$Repository,
        [Parameter(Mandatory = $true)][string]$Base,
        [string]$Head = 'WORKING_TREE'
    )

    $output = @(& bash $BashFingerprint --repository $Repository --base $Base --head $Head 2>&1)
    if ($LASTEXITCODE -ne 0) {
        throw "Bash fingerprint failed: $($output -join [Environment]::NewLine)"
    }
    return [string]$output[-1]
}

try {
    Assert-True (Test-Path -LiteralPath $PowerShellFingerprint -PathType Leaf) 'PowerShell fingerprint helper is missing'
    Assert-True ($null -ne (Get-Command git -ErrorAction SilentlyContinue)) 'git is required for the fingerprint test'

    New-Item -ItemType Directory -Path $Temp -Force | Out-Null
    $repository = Join-Path $Temp 'repository with spaces'
    New-Item -ItemType Directory -Path $repository -Force | Out-Null
    Invoke-GitCommand @('-C', $repository, 'init', '-q') | Out-Null
    Invoke-GitCommand @('-C', $repository, 'config', 'user.name', 'Harness Test') | Out-Null
    Invoke-GitCommand @('-C', $repository, 'config', 'user.email', 'harness@example.invalid') | Out-Null
    Invoke-GitCommand @('-C', $repository, 'config', 'commit.gpgsign', 'false') | Out-Null

    Write-TestFile -Path (Join-Path $repository '.gitattributes') -Content "tracked.txt diff=fingerprint-textconv`n"
    Write-TestFile -Path (Join-Path $repository 'tracked.txt') -Content "base`n"
    Invoke-GitCommand @('-C', $repository, 'add', '.gitattributes', 'tracked.txt') | Out-Null
    Invoke-GitCommand @('-C', $repository, 'commit', '-qm', 'base') | Out-Null
    $baseOutput = @(Invoke-GitCommand @('-C', $repository, 'rev-parse', 'HEAD'))
    $base = [string]$baseOutput[-1]

    $clean = Get-PowerShellFingerprint -Repository $repository -Base $base
    Assert-True ($clean -eq (Get-PowerShellFingerprint -Repository $repository -Base $base)) 'PowerShell fingerprint is not reproducible'

    $bashAvailable = $null -ne (Get-Command bash -ErrorAction SilentlyContinue)
    if ($bashAvailable) {
        Assert-True ($clean -eq (Get-BashFingerprint -Repository $repository -Base $base)) 'Clean Bash and PowerShell fingerprints differ'
    }

    Invoke-GitCommand @('-C', $repository, 'config', 'diff.external', 'false') | Out-Null
    Write-TestFile -Path (Join-Path $repository 'tracked.txt') -Content "tracked mutation`n"
    $unstaged = Get-PowerShellFingerprint -Repository $repository -Base $base
    Assert-True ($unstaged -ne $clean) 'Tracked mutation did not change the PowerShell fingerprint'
    Invoke-GitCommand @('-C', $repository, 'add', 'tracked.txt') | Out-Null
    $staged = Get-PowerShellFingerprint -Repository $repository -Base $base
    Assert-True ($staged -eq $unstaged) 'Staging changed the PowerShell target fingerprint'
    Invoke-GitCommand @('-C', $repository, 'config', '--unset', 'diff.external') | Out-Null

    Write-TestFile -Path (Join-Path $repository 'untracked file.txt') -Content "untracked`n"
    $untracked = Get-PowerShellFingerprint -Repository $repository -Base $base
    Assert-True ($untracked -ne $staged) 'Untracked content did not change the PowerShell fingerprint'
    if ($bashAvailable) {
        Assert-True ($untracked -eq (Get-BashFingerprint -Repository $repository -Base $base)) 'Dirty Bash and PowerShell fingerprints differ'
    }
    if ([System.IO.Path]::DirectorySeparatorChar -ne '\' -and
        $null -ne (Get-Command chmod -ErrorAction SilentlyContinue)) {
        & chmod +x (Join-Path $repository 'untracked file.txt')
        Assert-True ($LASTEXITCODE -eq 0) 'Unable to mark the untracked fixture executable'
        $executable = Get-PowerShellFingerprint -Repository $repository -Base $base
        Assert-True ($executable -ne $untracked) 'Executable mode did not change the PowerShell fingerprint'
        if ($bashAvailable) {
            Assert-True ($executable -eq (Get-BashFingerprint -Repository $repository -Base $base)) 'Executable Bash and PowerShell fingerprints differ'
        }
    }
    if ([System.IO.Path]::DirectorySeparatorChar -ne '\') {
        New-Item -ItemType SymbolicLink -Path (Join-Path $repository 'untracked-link') `
            -Target 'tracked.txt' | Out-Null
        $symlink = Get-PowerShellFingerprint -Repository $repository -Base $base
        if ($bashAvailable) {
            Assert-True ($symlink -eq (Get-BashFingerprint -Repository $repository -Base $base)) 'Symbolic-link Bash and PowerShell fingerprints differ'
        }
        Remove-Item -LiteralPath (Join-Path $repository 'untracked-link') -Force
    }

    Invoke-GitCommand @('-C', $repository, 'add', 'tracked.txt', 'untracked file.txt') | Out-Null
    Invoke-GitCommand @('-C', $repository, 'commit', '-qm', 'head') | Out-Null
    $headOutput = @(Invoke-GitCommand @('-C', $repository, 'rev-parse', 'HEAD'))
    $head = [string]$headOutput[-1]
    $range = Get-PowerShellFingerprint -Repository $repository -Base $base -Head $head
    Write-TestFile -Path (Join-Path $repository 'working-tree-only.txt') -Content "ignored by range`n"
    Assert-True ($range -eq (Get-PowerShellFingerprint -Repository $repository -Base $base -Head $head)) 'Commit-range fingerprint included working-tree content'
    if ($bashAvailable) {
        Assert-True ($range -eq (Get-BashFingerprint -Repository $repository -Base $base -Head $head)) 'Commit-range Bash and PowerShell fingerprints differ'
    }

    Remove-Item -LiteralPath (Join-Path $repository 'working-tree-only.txt') -Force
    $submoduleSource = Join-Path $Temp 'submodule source'
    New-Item -ItemType Directory -Path $submoduleSource -Force | Out-Null
    Invoke-GitCommand @('-C', $submoduleSource, 'init', '-q') | Out-Null
    Invoke-GitCommand @('-C', $submoduleSource, 'config', 'user.name', 'Harness Test') | Out-Null
    Invoke-GitCommand @('-C', $submoduleSource, 'config', 'user.email', 'harness@example.invalid') | Out-Null
    Invoke-GitCommand @('-C', $submoduleSource, 'config', 'commit.gpgsign', 'false') | Out-Null
    Write-TestFile -Path (Join-Path $submoduleSource 'state.txt') -Content "clean`n"
    Invoke-GitCommand @('-C', $submoduleSource, 'add', 'state.txt') | Out-Null
    Invoke-GitCommand @('-C', $submoduleSource, 'commit', '-qm', 'initial') | Out-Null
    Invoke-GitCommand @(
        '-c', 'protocol.file.allow=always', '-C', $repository,
        'submodule', 'add', '-q', $submoduleSource, 'dependency'
    ) | Out-Null
    Invoke-GitCommand @('-C', $repository, 'commit', '-qam', 'add submodule') | Out-Null
    $submoduleBaseOutput = @(Invoke-GitCommand @('-C', $repository, 'rev-parse', 'HEAD'))
    $submoduleBase = [string]$submoduleBaseOutput[-1]
    Get-PowerShellFingerprint -Repository $repository -Base $submoduleBase | Out-Null

    Write-TestFile -Path (Join-Path $repository 'dependency/state.txt') -Content "dirty`n"
    $powerShellExecutable = (Get-Process -Id $PID).Path
    $dirtyOutput = @(& $powerShellExecutable -NoLogo -NoProfile -File $PowerShellFingerprint `
        -Repository $repository -Base $submoduleBase 2>&1)
    Assert-True ($LASTEXITCODE -ne 0) 'Dirty submodule state was fingerprinted'
    Assert-True (($dirtyOutput -join [Environment]::NewLine).Contains('Dirty submodules are not supported')) 'Dirty submodule rejection lacked the expected error'

    Write-Host 'PowerShell git-review-target-v1 behavior and available Bash parity checks passed'
}
finally {
    if (Test-Path -LiteralPath $Temp) {
        Remove-Item -LiteralPath $Temp -Recurse -Force
    }
}
