[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$SourceRoot,
    [Parameter(Mandatory = $true)][string]$Target,
    [Alias('Profile')]
    [ValidateSet('core', 'detected', 'full')][string]$InstallProfile = 'detected',
    [switch]$DryRun,
    [switch]$Force,
    [switch]$SkipExisting,
    [switch]$Yes
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$BeginMarker = '<!-- HARNESS:BEGIN -->'
$EndMarker = '<!-- HARNESS:END -->'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$State = @{ BackupRoot = $null }

if ($Force -and $SkipExisting) {
    throw '-Force and -SkipExisting cannot be used together.'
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

function Test-SamePath {
    param(
        [Parameter(Mandatory = $true)][string]$Left,
        [Parameter(Mandatory = $true)][string]$Right
    )

    $comparison = [System.StringComparison]::Ordinal
    if ([System.IO.Path]::DirectorySeparatorChar -eq '\') {
        $comparison = [System.StringComparison]::OrdinalIgnoreCase
    }
    return [string]::Equals($Left, $Right, $comparison)
}

function Join-RelativePath {
    param(
        [Parameter(Mandatory = $true)][string]$Root,
        [Parameter(Mandatory = $true)][string]$Relative
    )

    $result = $Root
    foreach ($part in ($Relative -split '/')) {
        $result = Join-Path -Path $result -ChildPath $part
    }
    return $result
}

function Write-Utf8File {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Content
    )

    [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
}

function Backup-Existing {
    param([Parameter(Mandatory = $true)][string]$Relative)

    $destination = Join-RelativePath -Root $TargetRoot -Relative $Relative
    if ($DryRun -or -not (Test-Path -LiteralPath $destination)) {
        return
    }
    if ([string]::IsNullOrWhiteSpace($State.BackupRoot)) {
        $backupParent = Join-Path $TargetRoot '.harness-backup'
        New-Item -ItemType Directory -Path $backupParent -Force | Out-Null
        $backupName = 'install.{0}.{1}' -f (
            [DateTime]::UtcNow.ToString('yyyyMMddHHmmss')
        ), ([guid]::NewGuid().ToString('N').Substring(0, 8))
        $State.BackupRoot = Join-Path $backupParent $backupName
        New-Item -ItemType Directory -Path $State.BackupRoot -Force | Out-Null
    }

    $backupDestination = Join-RelativePath -Root $State.BackupRoot -Relative $Relative
    New-Item -ItemType Directory -Path (Split-Path -Parent $backupDestination) -Force | Out-Null
    Copy-Item -LiteralPath $destination -Destination $backupDestination -Recurse -Force
}

function Install-Path {
    param([Parameter(Mandatory = $true)][string]$Relative)

    $source = Join-RelativePath -Root $SourceRoot -Relative $Relative
    $destination = Join-RelativePath -Root $TargetRoot -Relative $Relative
    if (-not (Test-Path -LiteralPath $source)) {
        throw "Harness source is missing: $Relative"
    }
    if ($Force) {
        Backup-Existing -Relative $Relative
    }
    if ($DryRun) {
        Write-Host "Would install: $Relative"
        return
    }

    if (Test-Path -LiteralPath $source -PathType Leaf) {
        if (Test-Path -LiteralPath $destination) {
            if (-not $Force) {
                return
            }
            if (Test-Path -LiteralPath $destination -PathType Container) {
                Remove-Item -LiteralPath $destination -Recurse -Force
            }
        }
        New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
        Copy-Item -LiteralPath $source -Destination $destination -Force
        return
    }

    if ((Test-Path -LiteralPath $destination) -and
        -not (Test-Path -LiteralPath $destination -PathType Container)) {
        if (-not $Force) {
            Write-Host "Keeping existing path: $Relative"
            return
        }
        Remove-Item -LiteralPath $destination -Force
    }
    New-Item -ItemType Directory -Path $destination -Force | Out-Null

    $sourcePrefix = $source.TrimEnd([char[]]'\/') + [System.IO.Path]::DirectorySeparatorChar
    foreach ($item in (Get-ChildItem -LiteralPath $source -Recurse -Force)) {
        $childRelative = $item.FullName.Substring($sourcePrefix.Length)
        $childDestination = Join-Path $destination $childRelative
        if ($item.PSIsContainer) {
            if ((Test-Path -LiteralPath $childDestination) -and
                -not (Test-Path -LiteralPath $childDestination -PathType Container)) {
                if (-not $Force) {
                    throw "Cannot merge directory onto existing file: $childDestination"
                }
                Remove-Item -LiteralPath $childDestination -Force
            }
            New-Item -ItemType Directory -Path $childDestination -Force | Out-Null
            continue
        }
        if ((Test-Path -LiteralPath $childDestination) -and -not $Force) {
            continue
        }
        if (Test-Path -LiteralPath $childDestination -PathType Container) {
            Remove-Item -LiteralPath $childDestination -Recurse -Force
        }
        New-Item -ItemType Directory -Path (Split-Path -Parent $childDestination) -Force | Out-Null
        Copy-Item -LiteralPath $item.FullName -Destination $childDestination -Force
    }
}

function Install-Skill {
    param([Parameter(Mandatory = $true)][string]$Skill)

    $relative = ".agents/skills/$Skill"
    $destination = Join-RelativePath -Root $TargetRoot -Relative $relative
    if ((Test-Path -LiteralPath $destination) -and -not $Force) {
        Write-Host "Keeping existing Codex skill: $relative"
        return
    }
    if ((Test-Path -LiteralPath $destination) -and $Force) {
        Backup-Existing -Relative $relative
        if (-not $DryRun) {
            Remove-Item -LiteralPath $destination -Recurse -Force
        }
    }
    Install-Path -Relative $relative
}

function Install-ReviewerConfig {
    $relative = '.harness/reviewers.json'
    $destination = Join-RelativePath -Root $TargetRoot -Relative $relative
    if (Test-Path -LiteralPath $destination) {
        Write-Host "Keeping consumer reviewer config: $relative"
        return
    }
    Install-Path -Relative $relative
}

function Remove-LegacySkillPayload {
    $relative = '.harness/skills'
    $destination = Join-RelativePath -Root $TargetRoot -Relative $relative
    if (-not $Force -or -not (Test-Path -LiteralPath $destination)) {
        return
    }
    if ($DryRun) {
        Write-Host "Would remove legacy skill payload: $destination"
        return
    }
    Backup-Existing -Relative $relative
    Remove-Item -LiteralPath $destination -Recurse -Force
}

function Get-MarkerIndex {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [AllowEmptyString()]
        [string[]]$Lines,
        [Parameter(Mandatory = $true)][string]$Marker
    )

    $indexes = New-Object System.Collections.Generic.List[int]
    for ($index = 0; $index -lt $Lines.Count; $index++) {
        if ($Lines[$index] -ceq $Marker) {
            $indexes.Add($index)
        }
    }
    return $indexes.ToArray()
}

function Install-AgentEntrypoint {
    $source = Join-Path $SourceRoot 'AGENTS.md'
    $destination = Join-Path $TargetRoot 'AGENTS.md'
    $sourceLines = [System.IO.File]::ReadAllLines($source)
    $sourceBegin = @(Get-MarkerIndex -Lines $sourceLines -Marker $BeginMarker)
    $sourceEnd = @(Get-MarkerIndex -Lines $sourceLines -Marker $EndMarker)
    if ($sourceBegin.Count -ne 1 -or $sourceEnd.Count -ne 1 -or
        $sourceBegin[0] -ge $sourceEnd[0]) {
        throw 'Source AGENTS.md lacks one canonical Harness block.'
    }
    $canonicalBlock = @($sourceLines[$sourceBegin[0]..$sourceEnd[0]])

    if (-not (Test-Path -LiteralPath $destination)) {
        Install-Path -Relative 'AGENTS.md'
        return
    }
    $targetLines = [System.IO.File]::ReadAllLines($destination)
    $targetBegin = @(Get-MarkerIndex -Lines $targetLines -Marker $BeginMarker)
    $targetEnd = @(Get-MarkerIndex -Lines $targetLines -Marker $EndMarker)
    if ($targetBegin.Count -ne $targetEnd.Count -or $targetBegin.Count -gt 1 -or
        ($targetBegin.Count -eq 1 -and $targetBegin[0] -ge $targetEnd[0])) {
        throw 'Target AGENTS.md has malformed Harness markers.'
    }
    if ($targetBegin.Count -eq 1 -and -not $Force) {
        Write-Host 'Keeping existing Harness block in AGENTS.md'
        return
    }
    if ($DryRun) {
        Write-Host "Would update Harness block in $destination"
        return
    }

    Backup-Existing -Relative 'AGENTS.md'
    $newLines = New-Object System.Collections.Generic.List[string]
    if ($targetBegin.Count -eq 0) {
        foreach ($line in $targetLines) { $newLines.Add($line) }
        if ($targetLines.Count -gt 0) { $newLines.Add('') }
        foreach ($line in $canonicalBlock) { $newLines.Add($line) }
    }
    else {
        for ($index = 0; $index -lt $targetBegin[0]; $index++) {
            $newLines.Add($targetLines[$index])
        }
        foreach ($line in $canonicalBlock) { $newLines.Add($line) }
        for ($index = $targetEnd[0] + 1; $index -lt $targetLines.Count; $index++) {
            $newLines.Add($targetLines[$index])
        }
    }
    $content = [string]::Join([Environment]::NewLine, $newLines.ToArray()) + [Environment]::NewLine
    Write-Utf8File -Path $destination -Content $content
}

function Update-IgnoreFile {
    $ignore = Join-Path $TargetRoot '.gitignore'
    $rules = @(
        '.harness/runtime/', '.harness/cache/', '.harness/tmp/', '.harness/logs/',
        '.harness/sessions/', '.harness/evidence/local/', '.harness/test-output/', '.harness/*.db'
    )
    if ($DryRun) {
        Write-Host "Would ensure harness local-state rules in $ignore"
        return
    }
    if ((Test-Path -LiteralPath $ignore) -and
        -not (Test-Path -LiteralPath $ignore -PathType Leaf)) {
        throw "Target .gitignore is not a file: $ignore"
    }
    $existing = @()
    if (Test-Path -LiteralPath $ignore) {
        $existing = @([System.IO.File]::ReadAllLines($ignore))
    }
    $lines = New-Object System.Collections.Generic.List[string]
    foreach ($line in $existing) { $lines.Add($line) }
    foreach ($rule in $rules) {
        if ($existing -notcontains $rule) { $lines.Add($rule) }
    }
    $content = [string]::Join([Environment]::NewLine, $lines.ToArray()) + [Environment]::NewLine
    Write-Utf8File -Path $ignore -Content $content
}

if (-not (Test-Path -LiteralPath $Target -PathType Container)) {
    throw "Target directory does not exist: $Target"
}
if (-not (Test-Path -LiteralPath $SourceRoot -PathType Container)) {
    throw "Harness source directory does not exist: $SourceRoot"
}
$TargetRoot = Get-NormalizedExistingPath -Path $Target
$SourceRoot = Get-NormalizedExistingPath -Path $SourceRoot
if (Test-SamePath -Left $TargetRoot -Right $SourceRoot) {
    throw 'Target cannot be the harness source repository itself.'
}

Write-Host "Installing harness profile '$InstallProfile' into: $TargetRoot"
if (-not $DryRun -and -not $Yes) {
    if ([Console]::IsInputRedirected) {
        throw 'Confirmation requires an interactive console; pass -Yes for non-interactive installation.'
    }
    $confirmation = Read-Host 'Continue? [y/N]'
    if ($confirmation -notmatch '^(?i:y|yes)$') {
        Write-Host 'Install cancelled.'
        return
    }
}

Install-AgentEntrypoint
foreach ($path in @('.harness/README.md', '.harness/docs', '.harness/templates')) {
    Install-Path -Relative $path
}

$coreSkills = @('engineering-execution', 'code-review', 'project-overview', 'brainstorming')
$specializedSkills = @('backend-drf', 'frontend-react', 'mobile-react-native', 'devops-k8s')
$workflowSkills = @('commit-code', 'create-pr', 'captain-lead-orchestration', 'captain-fleet-orchestration', 'antigravity-code-review', 'cross-code-review')
$selectedSkills = New-Object System.Collections.Generic.List[string]
foreach ($skill in $coreSkills) { $selectedSkills.Add($skill) }
if ($InstallProfile -ceq 'detected') {
    $detector = Join-Path $SourceRoot 'scripts/detect-skills.ps1'
    if (-not (Test-Path -LiteralPath $detector -PathType Leaf)) {
        throw 'Harness source is missing: scripts/detect-skills.ps1'
    }
    foreach ($skill in @(& $detector -Target $TargetRoot -NamesOnly)) {
        $selectedSkills.Add($skill)
    }
}
elseif ($InstallProfile -ceq 'full') {
    foreach ($skill in ($specializedSkills + $workflowSkills)) { $selectedSkills.Add($skill) }
    Install-ReviewerConfig
}

foreach ($skill in $selectedSkills) { Install-Skill -Skill $skill }
Remove-LegacySkillPayload
if (-not $DryRun) {
    New-Item -ItemType Directory -Path (Join-Path $TargetRoot '.harness/tasks') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $TargetRoot '.harness/decisions') -Force | Out-Null
}
Update-IgnoreFile

if (-not [string]::IsNullOrWhiteSpace($State.BackupRoot)) {
    Write-Host "Backup: $($State.BackupRoot)"
}
Write-Host ('Selected skills: ' + [string]::Join(' ', $selectedSkills.ToArray()))
Write-Host 'Project orientation: invoke $project-overview; request persistence to adopt .harness/project-map.md'
Write-Host 'Install complete'
