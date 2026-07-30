[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$Installer = Join-Path $Root 'scripts/install-harness.ps1'
$Temp = Join-Path ([System.IO.Path]::GetTempPath()) ('harness-pwsh-test-' + [guid]::NewGuid().ToString('N'))

function Assert-True {
    param(
        [Parameter(Mandatory = $true)][bool]$Condition,
        [Parameter(Mandatory = $true)][string]$Message
    )

    if (-not $Condition) {
        throw $Message
    }
}

function Assert-FileContent {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Text
    )

    Assert-True -Condition (Test-Path -LiteralPath $Path -PathType Leaf) -Message "Missing file: $Path"
    $content = [System.IO.File]::ReadAllText($Path)
    Assert-True -Condition $content.Contains($Text) -Message "Expected '$Text' in $Path"
}

try {
    New-Item -ItemType Directory -Path $Temp -Force | Out-Null

    $core = Join-Path $Temp 'core'
    New-Item -ItemType Directory -Path $core -Force | Out-Null
    & $Installer -Target $core -Profile core -Yes | Out-Null
    Assert-True (Test-Path (Join-Path $core 'AGENTS.md') -PathType Leaf) 'Core profile omitted AGENTS.md'
    Assert-True (Test-Path (Join-Path $core '.agents/skills/engineering-execution/SKILL.md') -PathType Leaf) 'Core profile omitted engineering-execution'
    Assert-True (Test-Path (Join-Path $core '.agents/skills/project-overview/references/project-map-contract.md') -PathType Leaf) 'Core profile omitted project-overview references'
    Assert-True (-not (Test-Path (Join-Path $core '.agents/skills/backend-drf'))) 'Core profile installed a specialized skill'
    Assert-True (-not (Test-Path (Join-Path $core '.agents/skills/captain-lead-orchestration'))) 'Core profile installed captain orchestration'
    Assert-True (-not (Test-Path (Join-Path $core '.agents/skills/captain-fleet-orchestration'))) 'Core profile installed captain fleet orchestration'
    Assert-True (-not (Test-Path (Join-Path $core '.harness/reviewers.json'))) 'Core profile installed reviewer config'
    Assert-FileContent -Path (Join-Path $core '.gitignore') -Text '.harness/runtime/'

    $detected = Join-Path $Temp 'detected'
    New-Item -ItemType Directory -Path $detected -Force | Out-Null
    [System.IO.File]::WriteAllText(
        (Join-Path $detected 'package.json'),
        '{"dependencies":{"react":"latest","react-dom":"latest"}}'
    )
    & $Installer -Target $detected -Yes | Out-Null
    Assert-True (Test-Path (Join-Path $detected '.agents/skills/frontend-react/SKILL.md') -PathType Leaf) 'Detected profile missed React evidence'
    Assert-True (-not (Test-Path (Join-Path $detected '.agents/skills/backend-drf'))) 'Detected profile guessed Django without evidence'
    Assert-True (-not (Test-Path (Join-Path $detected '.agents/skills/create-pr'))) 'Detected profile installed an explicit workflow skill'
    Assert-True (-not (Test-Path (Join-Path $detected '.agents/skills/captain-lead-orchestration'))) 'Detected profile installed captain orchestration'
    Assert-True (-not (Test-Path (Join-Path $detected '.agents/skills/captain-fleet-orchestration'))) 'Detected profile installed captain fleet orchestration'

    $full = Join-Path $Temp 'full'
    New-Item -ItemType Directory -Path $full -Force | Out-Null
    & $Installer -Target $full -Profile full -Yes | Out-Null
    foreach ($skill in @(
        'engineering-execution', 'code-review', 'project-overview', 'brainstorming',
        'backend-drf', 'frontend-react', 'mobile-react-native', 'devops-k8s',
        'commit-code', 'create-pr', 'captain-lead-orchestration',
        'captain-fleet-orchestration',
        'antigravity-code-review', 'cross-code-review'
    )) {
        Assert-True (Test-Path (Join-Path $full ".agents/skills/$skill/SKILL.md") -PathType Leaf) "Full profile omitted $skill"
    }
    $reviewers = Join-Path $full '.harness/reviewers.json'
    Assert-FileContent -Path $reviewers -Text '"model": "gpt-5.6-terra"'
    Assert-FileContent -Path $reviewers -Text '"sandbox": "workspace-write"'
    Assert-True (Test-Path (Join-Path $full '.harness/templates/task-lead-brief.md') -PathType Leaf) 'Full profile omitted task lead brief'
    Assert-True (Test-Path (Join-Path $full '.harness/templates/fleet-plan.md') -PathType Leaf) 'Full profile omitted fleet plan'
    Assert-True (Test-Path (Join-Path $full '.agents/skills/antigravity-code-review/scripts/fingerprint-target.ps1') -PathType Leaf) 'Full profile omitted native PowerShell fingerprint helper'
    Assert-FileContent -Path (Join-Path $full '.agents/skills/cross-code-review/SKILL.md') -Text 'Windows PowerShell 5.1'
    Assert-FileContent -Path (Join-Path $full '.agents/skills/captain-lead-orchestration/SKILL.md') -Text 'Windows PowerShell 5.1'
    Assert-FileContent -Path (Join-Path $full '.agents/skills/captain-fleet-orchestration/SKILL.md') -Text 'Windows PowerShell 5.1'
    Assert-FileContent -Path $reviewers -Text '"target_mutation_policy": "detect-and-block"'
    [System.IO.File]::WriteAllText($reviewers, '{"consumer_model":"keep-me"}')
    & $Installer -Target $full -Profile full -Force -Yes | Out-Null
    Assert-FileContent -Path $reviewers -Text '"consumer_model":"keep-me"'

    $merge = Join-Path $Temp 'merge'
    New-Item -ItemType Directory -Path $merge -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $merge 'AGENTS.md'), "consumer-owned instructions`n")
    & $Installer -Target $merge -Profile core -Yes | Out-Null
    Assert-FileContent -Path (Join-Path $merge 'AGENTS.md') -Text 'consumer-owned instructions'
    Assert-FileContent -Path (Join-Path $merge 'AGENTS.md') -Text '<!-- HARNESS:BEGIN -->'
    & $Installer -Target $merge -Profile core -Force -Yes | Out-Null
    Assert-FileContent -Path (Join-Path $merge 'AGENTS.md') -Text '## Harness'
    $agentBackups = @(Get-ChildItem -LiteralPath (Join-Path $merge '.harness-backup') -Recurse -File -Filter 'AGENTS.md')
    Assert-True ($agentBackups.Count -ge 2) 'AGENTS.md updates were not backed up'

    $collision = Join-Path $Temp 'collision'
    $consumerSkill = Join-Path $collision '.agents/skills/project-overview/SKILL.md'
    $legacySkill = Join-Path $collision '.harness/skills/legacy/SKILL.md'
    New-Item -ItemType Directory -Path (Split-Path -Parent $consumerSkill) -Force | Out-Null
    New-Item -ItemType Directory -Path (Split-Path -Parent $legacySkill) -Force | Out-Null
    [System.IO.File]::WriteAllText($consumerSkill, "consumer-owned skill`n")
    [System.IO.File]::WriteAllText($legacySkill, "legacy harness skill`n")
    & $Installer -Target $collision -Profile core -Yes | Out-Null
    Assert-FileContent -Path $consumerSkill -Text 'consumer-owned skill'
    Assert-True (Test-Path $legacySkill -PathType Leaf) 'Default install removed legacy skills'
    & $Installer -Target $collision -Profile core -Force -Yes | Out-Null
    Assert-FileContent -Path $consumerSkill -Text 'name: project-overview'
    Assert-True (-not (Test-Path (Join-Path $collision '.harness/skills'))) 'Force install kept legacy skills'
    $backupPath = Join-Path $collision '.harness-backup'
    $skillBackups = @(Get-ChildItem -LiteralPath $backupPath -Recurse -File -Force -Filter 'SKILL.md')
    $skillBackupContents = @($skillBackups | ForEach-Object { [System.IO.File]::ReadAllText($_.FullName) })
    $consumerSkillBackups = @($skillBackupContents | Where-Object { $_.Contains('consumer-owned skill') })
    $legacySkillBackups = @($skillBackupContents | Where-Object { $_.Contains('legacy harness skill') })
    Assert-True ($consumerSkillBackups.Count -ge 1) 'Force install omitted the consumer skill backup'
    Assert-True ($legacySkillBackups.Count -ge 1) 'Force install omitted the legacy skill backup'

    $dry = Join-Path $Temp 'dry'
    New-Item -ItemType Directory -Path $dry -Force | Out-Null
    & $Installer -Target $dry -Profile detected -DryRun | Out-Null
    Assert-True (-not (Test-Path (Join-Path $dry 'AGENTS.md'))) 'Dry run wrote AGENTS.md'
    Assert-True (-not (Test-Path (Join-Path $dry '.harness'))) 'Dry run wrote .harness'
    Assert-True (-not (Test-Path (Join-Path $dry '.agents'))) 'Dry run wrote .agents'
    Assert-True (-not (Test-Path (Join-Path $dry '.gitignore'))) 'Dry run wrote .gitignore'

    $conflictFailed = $false
    try {
        & $Installer -Target $dry -Profile core -Force -SkipExisting -Yes | Out-Null
    }
    catch {
        $conflictFailed = $true
    }
    Assert-True $conflictFailed 'Force and SkipExisting were accepted together'

    $archiveParent = Join-Path $Temp 'archive-parent'
    $archiveSource = Join-Path $archiveParent 'ai-agent-orchestration-main'
    New-Item -ItemType Directory -Path (Join-Path $archiveSource 'scripts') -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $Root 'AGENTS.md') -Destination $archiveSource
    Copy-Item -LiteralPath (Join-Path $Root '.harness') -Destination $archiveSource -Recurse
    Copy-Item -LiteralPath (Join-Path $Root '.agents') -Destination $archiveSource -Recurse
    Copy-Item -LiteralPath $Installer -Destination (Join-Path $archiveSource 'scripts/install-harness.ps1')
    Copy-Item -LiteralPath (Join-Path $Root 'scripts/install-harness-core.ps1') -Destination (Join-Path $archiveSource 'scripts/install-harness-core.ps1')
    Copy-Item -LiteralPath (Join-Path $Root 'scripts/detect-skills.ps1') -Destination (Join-Path $archiveSource 'scripts/detect-skills.ps1')
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = Join-Path $Temp 'source.zip'
    [System.IO.Compression.ZipFile]::CreateFromDirectory($archiveParent, $archive)

    $archiveTarget = Join-Path $Temp 'archive-target'
    New-Item -ItemType Directory -Path $archiveTarget -Force | Out-Null
    $installerBlock = [scriptblock]::Create([System.IO.File]::ReadAllText($Installer))
    & $installerBlock -ArchivePath $archive -Target $archiveTarget -Profile core -Yes | Out-Null
    Assert-True (Test-Path (Join-Path $archiveTarget 'AGENTS.md') -PathType Leaf) 'Scriptblock bootstrap did not install AGENTS.md'
    Assert-True (Test-Path (Join-Path $archiveTarget '.agents/skills/code-review/SKILL.md') -PathType Leaf) 'Scriptblock bootstrap did not install core skills'

    Write-Host 'PowerShell installer profiles, detection, merge, backup, dry-run, and bootstrap archive modes passed'
}
finally {
    if (Test-Path -LiteralPath $Temp) {
        Remove-Item -LiteralPath $Temp -Recurse -Force
    }
}
