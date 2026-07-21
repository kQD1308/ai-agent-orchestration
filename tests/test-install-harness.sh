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

bootstrap="$root/scripts/install.sh"
archive_parent="$temp/archive-parent"
archive_source="$archive_parent/ai-agent-orchestration-main"
archive="$temp/source.tar.gz"
mkdir -p "$archive_source"
rsync -a --exclude '.git/' "$root/" "$archive_source/"
tar -czf "$archive" -C "$archive_parent" "$(basename "$archive_source")"

fake_bin="$temp/fake-bin"
mkdir -p "$fake_bin"
cat >"$fake_bin/curl" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

output=""
url=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --output)
      output="${2:-}"
      shift 2
      ;;
    https://*)
      url="$1"
      shift
      ;;
    *)
      shift
      ;;
  esac
done
[[ -n "$output" ]]
[[ "$url" == "https://github.com/kQD1308/ai-agent-orchestration/archive/refs/heads/main.tar.gz" ]]
cp "$FAKE_ARCHIVE" "$output"
EOF
chmod +x "$fake_bin/curl"

remote_target="$temp/remote-target"
bootstrap_tmp="$temp/bootstrap-tmp"
mkdir -p "$remote_target" "$bootstrap_tmp"
(
  cd "$remote_target"
  PATH="$fake_bin:$PATH" FAKE_ARCHIVE="$archive" TMPDIR="$bootstrap_tmp" \
    bash -s -- --profile core <"$bootstrap" >/dev/null
)
[[ -f "$remote_target/AGENTS.md" ]]
[[ -f "$remote_target/.harness/skills/engineering-execution/SKILL.md" ]]
[[ ! -e "$remote_target/.harness/skills/backend-drf" ]]
[[ -z "$(find "$bootstrap_tmp" -mindepth 1 -maxdepth 1 -print -quit)" ]]

echo "installer core, detected, full, merge, backup, dry-run, and remote bootstrap modes passed"
