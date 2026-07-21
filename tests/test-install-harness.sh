#!/usr/bin/env bash

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
installer="$root/scripts/install-harness.sh"
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT

core="$temp/core"
mkdir -p "$core"
touch "$core/manage.py"
"$installer" --target "$core" --profile core >/dev/null
[[ -f "$core/AGENTS.md" ]]
[[ -f "$core/.harness/skills/engineering-execution/SKILL.md" ]]
[[ -f "$core/.harness/skills/code-review/SKILL.md" ]]
[[ ! -e "$core/.harness/skills/backend-drf" ]]
[[ -d "$core/.harness/tasks" && -d "$core/.harness/decisions" ]]
[[ ! -e "$core/.harness/tasks/TSK-001" ]]
grep -Fxq '.harness/runtime/' "$core/.gitignore"

detected="$temp/detected"
mkdir -p "$detected"
printf '{"dependencies":{"react":"latest","react-dom":"latest"}}\n' >"$detected/package.json"
"$installer" --target "$detected" >/dev/null
[[ -f "$detected/.harness/skills/frontend-react/SKILL.md" ]]
[[ ! -e "$detected/.harness/skills/backend-drf" ]]
[[ ! -e "$detected/.harness/skills/create-pr" ]]

full="$temp/full"
mkdir -p "$full"
"$installer" --target "$full" --profile full >/dev/null
for skill in engineering-execution code-review backend-drf frontend-react mobile-react-native devops-k8s commit-code create-pr; do
  [[ -f "$full/.harness/skills/$skill/SKILL.md" ]]
done
[[ ! -e "$full/.harness/tasks/TSK-001" ]]

merge="$temp/merge"
mkdir -p "$merge"
printf 'consumer-owned instructions\n' >"$merge/AGENTS.md"
"$installer" --target "$merge" --profile core >/dev/null
grep -Fxq 'consumer-owned instructions' "$merge/AGENTS.md"
grep -Fxq '<!-- HARNESS:BEGIN -->' "$merge/AGENTS.md"

"$installer" --target "$merge" --profile core --force >/dev/null
grep -Fq '## Harness' "$merge/AGENTS.md"
grep -Fxq 'consumer-owned instructions' "$merge/AGENTS.md"
backup="$(find "$merge/.harness-backup" -type f -name AGENTS.md | head -n 1)"
[[ -n "$backup" ]]
grep -Fxq 'consumer-owned instructions' "$backup"

"$installer" --target "$merge" --profile core --force >/dev/null
backup_count="$(find "$merge/.harness-backup" -type f -name AGENTS.md | wc -l | tr -d ' ')"
[[ "$backup_count" -ge 2 ]]

dry="$temp/dry"
mkdir -p "$dry"
"$installer" --target "$dry" --profile detected --dry-run >/dev/null
[[ ! -e "$dry/AGENTS.md" ]]
[[ ! -e "$dry/.harness" ]]
[[ ! -e "$dry/.gitignore" ]]

echo "installer core, detected, full, merge, backup, and dry-run modes passed"
