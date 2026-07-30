[CmdletBinding()]
param(
    [Alias('Directory')]
    [string]$Target = (Get-Location).Path,
    [Alias('Profile')]
    [ValidateSet('core', 'detected', 'full')]
    [string]$InstallProfile = 'detected',
    [switch]$DryRun,
    [switch]$Force,
    [switch]$SkipExisting,
    [switch]$Yes,

    [Parameter(DontShow = $true)]
    [string]$ArchivePath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$Repository = 'kQD1308/ai-agent-orchestration'
$Ref = 'main'
$State = @{ TemporaryRoot = $null }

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

function Test-HarnessSource {
    param([Parameter(Mandatory = $true)][string]$Path)

    return (
        (Test-Path -LiteralPath (Join-Path $Path 'AGENTS.md') -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $Path '.harness') -PathType Container) -and
        (Test-Path -LiteralPath (Join-Path $Path '.agents/skills') -PathType Container) -and
        (Test-Path -LiteralPath (Join-Path $Path 'scripts/install-harness-core.ps1') -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $Path 'scripts/detect-skills.ps1') -PathType Leaf)
    )
}

function Get-HarnessSourceRoot {
    param(
        [AllowEmptyString()]
        [string]$RequestedArchivePath
    )

    if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
        $localCandidate = Join-Path $PSScriptRoot '..'
        if ((Test-Path -LiteralPath $localCandidate -PathType Container) -and
            (Test-HarnessSource -Path $localCandidate)) {
            return Get-NormalizedExistingPath -Path $localCandidate
        }
    }

    $temporaryName = 'harness-install-' + [guid]::NewGuid().ToString('N')
    $State.TemporaryRoot = Join-Path ([System.IO.Path]::GetTempPath()) $temporaryName
    $extractRoot = Join-Path $State.TemporaryRoot 'source'
    New-Item -ItemType Directory -Path $extractRoot -Force | Out-Null

    if (-not [string]::IsNullOrWhiteSpace($RequestedArchivePath)) {
        $archive = Get-NormalizedExistingPath -Path $RequestedArchivePath
    }
    else {
        $archive = Join-Path $State.TemporaryRoot 'harness.zip'
        $unixEpoch = [DateTime]::SpecifyKind([DateTime]'1970-01-01', [DateTimeKind]::Utc)
        $cacheBuster = [int64]([DateTime]::UtcNow - $unixEpoch).TotalSeconds
        $archiveUrl = "https://github.com/$Repository/archive/refs/heads/$Ref.zip?cache_bust=$cacheBuster"
        Write-Host "Downloading Harness from $Repository@$Ref..."
        if (-not ([Net.ServicePointManager]::SecurityProtocol -band [Net.SecurityProtocolType]::Tls12)) {
            [Net.ServicePointManager]::SecurityProtocol = (
                [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
            )
        }
        $previousProgress = $ProgressPreference
        try {
            $ProgressPreference = 'SilentlyContinue'
            Invoke-WebRequest -UseBasicParsing -Uri $archiveUrl -OutFile $archive
        }
        finally {
            $ProgressPreference = $previousProgress
        }
    }

    Expand-Archive -LiteralPath $archive -DestinationPath $extractRoot -Force
    $candidates = @(Get-Item -LiteralPath $extractRoot)
    $candidates += @(Get-ChildItem -LiteralPath $extractRoot -Directory -Force)
    $sourceCandidates = @(
        $candidates | Where-Object { Test-HarnessSource -Path $_.FullName }
    )
    if ($sourceCandidates.Count -ne 1) {
        throw 'Downloaded archive does not contain exactly one Harness source root.'
    }
    return Get-NormalizedExistingPath -Path $sourceCandidates[0].FullName
}

try {
    if (-not (Test-Path -LiteralPath $Target -PathType Container)) {
        throw "Target directory does not exist: $Target"
    }
    $sourceRoot = Get-HarnessSourceRoot -RequestedArchivePath $ArchivePath
    $coreInstaller = Join-Path $sourceRoot 'scripts/install-harness-core.ps1'
    $arguments = @{
        SourceRoot = $sourceRoot
        Target = $Target
        InstallProfile = $InstallProfile
        DryRun = [bool]$DryRun
        Force = [bool]$Force
        SkipExisting = [bool]$SkipExisting
        Yes = [bool]$Yes
    }
    & $coreInstaller @arguments
}
finally {
    if (-not [string]::IsNullOrWhiteSpace($State.TemporaryRoot) -and
        (Test-Path -LiteralPath $State.TemporaryRoot)) {
        Remove-Item -LiteralPath $State.TemporaryRoot -Recurse -Force
    }
}
