#!/usr/bin/env bash

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
installer="$root/scripts/install-harness.ps1"
core_installer="$root/scripts/install-harness-core.ps1"
detector="$root/scripts/detect-skills.ps1"
runtime_test="$root/tests/test-install-harness.ps1"
fingerprint_runtime_test="$root/tests/test-fingerprint-target.ps1"
fingerprint_helper="$root/.agents/skills/antigravity-code-review/scripts/fingerprint-target.ps1"

[[ -f "$installer" ]]
[[ -f "$core_installer" ]]
[[ -f "$detector" ]]
[[ -f "$runtime_test" ]]
[[ -f "$fingerprint_runtime_test" ]]
[[ -f "$fingerprint_helper" ]]
grep -Fq "[switch]\$Yes" "$installer"
grep -Fq "kQD1308/ai-agent-orchestration" "$installer"
grep -Fq "Invoke-WebRequest" "$installer"
grep -Fq "Expand-Archive" "$installer"
grep -Fq "target_mutation_policy" "$runtime_test"
grep -Fq "git-review-target-v1" "$fingerprint_helper"
grep -Fq "Windows PowerShell 5.1" "$root/.agents/skills/cross-code-review/SKILL.md"
grep -Fq "Windows PowerShell 5.1" "$root/.agents/skills/captain-lead-orchestration/SKILL.md"
grep -Fq "Windows PowerShell 5.1" "$root/.agents/skills/captain-fleet-orchestration/SKILL.md"
grep -Fq "scripts/install-harness.ps1" "$root/README.md"

if command -v pwsh >/dev/null 2>&1; then
  pwsh -NoLogo -NoProfile -File "$runtime_test"
  pwsh -NoLogo -NoProfile -File "$fingerprint_runtime_test"
else
  echo "PowerShell runtime unavailable; static installer and workflow contracts passed"
fi
