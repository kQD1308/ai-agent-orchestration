[CmdletBinding()]
param(
    [string]$Target = (Get-Location).Path,
    [switch]$NamesOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Target -PathType Container)) {
    throw "Target directory does not exist: $Target"
}
$TargetRoot = [System.IO.Path]::GetFullPath((Resolve-Path -LiteralPath $Target).Path)
$pathRoot = [System.IO.Path]::GetPathRoot($TargetRoot)
if ($TargetRoot.Length -gt $pathRoot.Length) {
    $TargetRoot = $TargetRoot.TrimEnd([char[]]'\/')
}

function Get-RepositoryFile {
    $excluded = @('.git', '.venv', 'node_modules')
    $pending = New-Object System.Collections.Generic.Stack[string]
    $pending.Push($TargetRoot)
    while ($pending.Count -gt 0) {
        $current = $pending.Pop()
        try {
            $items = @(Get-ChildItem -LiteralPath $current -Force -ErrorAction Stop)
        }
        catch {
            continue
        }
        foreach ($item in $items) {
            if ($item.PSIsContainer) {
                if ($excluded -contains $item.Name -or
                    ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
                    continue
                }
                $pending.Push($item.FullName)
            }
            else {
                Write-Output $item
            }
        }
    }
}

function Get-RelativeNormalizedPath {
    param([Parameter(Mandatory = $true)][string]$Path)

    return $Path.Substring($TargetRoot.Length).TrimStart([char[]]'\/').Replace('\', '/')
}

function Test-ExcludedSegment {
    param(
        [Parameter(Mandatory = $true)][string]$Relative,
        [Parameter(Mandatory = $true)][string[]]$Segments
    )

    foreach ($part in ($Relative -split '/')) {
        if ($Segments -contains $part) {
            return $true
        }
    }
    return $false
}

function Find-ContentEvidence {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [object[]]$Files,
        [Parameter(Mandatory = $true)][scriptblock]$FileSelector,
        [Parameter(Mandatory = $true)][string]$Pattern,
        [string[]]$ExcludedSegments = @()
    )

    foreach ($file in ($Files | Sort-Object FullName)) {
        $relative = Get-RelativeNormalizedPath -Path $file.FullName
        if ((Test-ExcludedSegment -Relative $relative -Segments $ExcludedSegments) -or
            -not (& $FileSelector $file)) {
            continue
        }
        try {
            $content = [System.IO.File]::ReadAllText($file.FullName)
        }
        catch {
            continue
        }
        if ([regex]::IsMatch($content, $Pattern, [Text.RegularExpressions.RegexOptions]::CultureInvariant)) {
            return $relative
        }
    }
    return $null
}

function Write-Skill {
    param(
        [Parameter(Mandatory = $true)][string]$Skill,
        [Parameter(Mandatory = $true)][string]$Evidence,
        [switch]$OnlyName
    )

    if ($OnlyName) {
        Write-Output $Skill
    }
    else {
        Write-Output "$Skill|high|$Evidence"
    }
}

$files = @(Get-RepositoryFile)
$djangoEvidence = $null
foreach ($file in ($files | Sort-Object FullName)) {
    if ($file.Name -ceq 'manage.py') {
        $djangoEvidence = Get-RelativeNormalizedPath -Path $file.FullName
        break
    }
}
if ($null -eq $djangoEvidence) {
    $djangoArguments = @{
        Files = $files
        FileSelector = {
            param($file)
            $file.Name -ceq 'pyproject.toml' -or
                $file.Name -like 'requirements*.txt' -or
                $file.Name -ceq 'Pipfile' -or
                $file.Name -ceq 'poetry.lock'
        }
        Pattern = '(^|[^A-Za-z0-9_-])(django|djangorestframework)([^A-Za-z0-9_-]|$)'
        ExcludedSegments = @('vendor', 'dist', 'build')
    }
    $djangoEvidence = Find-ContentEvidence @djangoArguments
}
if ($null -ne $djangoEvidence) {
    Write-Skill -Skill 'backend-drf' -Evidence $djangoEvidence -OnlyName:$NamesOnly
}

$reactArguments = @{
    Files = $files
    FileSelector = { param($file) $file.Name -ceq 'package.json' }
    Pattern = '"(react-dom|next|@vitejs/plugin-react)"\s*:'
    ExcludedSegments = @('vendor', 'dist', 'build')
}
$reactEvidence = Find-ContentEvidence @reactArguments
if ($null -ne $reactEvidence) {
    Write-Skill -Skill 'frontend-react' -Evidence $reactEvidence -OnlyName:$NamesOnly
}

$mobileArguments = @{
    Files = $files
    FileSelector = { param($file) $file.Name -ceq 'package.json' }
    Pattern = '"(expo|react-native)"\s*:'
    ExcludedSegments = @('vendor', 'dist', 'build')
}
$mobileEvidence = Find-ContentEvidence @mobileArguments
if ($null -ne $mobileEvidence) {
    Write-Skill -Skill 'mobile-react-native' -Evidence $mobileEvidence -OnlyName:$NamesOnly
}

foreach ($file in ($files | Sort-Object FullName)) {
    $relative = Get-RelativeNormalizedPath -Path $file.FullName
    if (Test-ExcludedSegment -Relative $relative -Segments @('vendor')) {
        continue
    }
    if ($file.Name -like 'Dockerfile*' -or $file.Name -ceq 'Chart.yaml' -or
        $relative -match '(^|/)\.github/workflows/.*\.ya?ml$' -or
        $relative -match '(^|/)(k8s|kubernetes)/.*\.ya?ml$' -or
        $relative -match '(^|/)helm/') {
        Write-Skill -Skill 'devops-k8s' -Evidence $relative -OnlyName:$NamesOnly
        break
    }
}
