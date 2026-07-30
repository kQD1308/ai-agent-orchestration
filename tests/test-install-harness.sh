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
[[ -f "$core/.agents/skills/engineering-execution/SKILL.md" ]]
[[ -f "$core/.agents/skills/code-review/SKILL.md" ]]
[[ -f "$core/.agents/skills/code-review/agents/openai.yaml" ]]
[[ -f "$core/.agents/skills/project-overview/SKILL.md" ]]
[[ -f "$core/.agents/skills/project-overview/agents/openai.yaml" ]]
[[ -f "$core/.agents/skills/project-overview/references/project-map-contract.md" ]]
[[ -f "$core/.agents/skills/brainstorming/SKILL.md" ]]
[[ -f "$core/.agents/skills/brainstorming/agents/openai.yaml" ]]
[[ ! -e "$core/.agents/skills/backend-drf" ]]
[[ ! -e "$core/.agents/skills/captain-lead-orchestration" ]]
[[ ! -e "$core/.agents/skills/captain-fleet-orchestration" ]]
[[ ! -e "$core/.agents/skills/antigravity-code-review" ]]
[[ ! -e "$core/.harness/reviewers.json" ]]
[[ ! -e "$core/.harness/skills" ]]
(
  cd "$core/.agents/skills/engineering-execution"
  [[ -f ../../../.harness/docs/EXECUTION.md ]]
)
(
  cd "$core/.agents/skills/code-review"
  [[ -f ../../../.harness/docs/QUALITY.md ]]
)
[[ -d "$core/.harness/tasks" && -d "$core/.harness/decisions" ]]
[[ ! -e "$core/.harness/tasks/TSK-001" ]]
grep -Fxq '.harness/runtime/' "$core/.gitignore"

detected="$temp/detected"
mkdir -p "$detected"
printf '{"dependencies":{"react":"latest","react-dom":"latest"}}\n' >"$detected/package.json"
"$installer" --target "$detected" >/dev/null
[[ -f "$detected/.agents/skills/project-overview/SKILL.md" ]]
[[ -f "$detected/.agents/skills/frontend-react/SKILL.md" ]]
[[ ! -e "$detected/.agents/skills/backend-drf" ]]
[[ ! -e "$detected/.agents/skills/create-pr" ]]
[[ ! -e "$detected/.agents/skills/captain-lead-orchestration" ]]
[[ ! -e "$detected/.agents/skills/captain-fleet-orchestration" ]]

full="$temp/full"
mkdir -p "$full"
"$installer" --target "$full" --profile full >/dev/null
for skill in engineering-execution code-review project-overview brainstorming backend-drf frontend-react mobile-react-native devops-k8s commit-code create-pr captain-lead-orchestration captain-fleet-orchestration antigravity-code-review cross-code-review; do
  [[ -f "$full/.agents/skills/$skill/SKILL.md" ]]
done
for reference in \
  frontend-react/references/react-vite-web-boilerplate.md \
  mobile-react-native/references/expo-react-native.md \
  devops-k8s/references/ci-cd-docker-k8s.md; do
  [[ -f "$full/.agents/skills/$reference" ]]
done
[[ -f "$full/.agents/skills/cross-code-review/references/synthesis-contract.md" ]]
[[ -f "$full/.agents/skills/cross-code-review/references/rebuttal-brief.md" ]]
[[ -f "$full/.harness/templates/task-lead-brief.md" ]]
[[ -f "$full/.harness/templates/fleet-plan.md" ]]
[[ -x "$full/.agents/skills/antigravity-code-review/scripts/fingerprint-target.sh" ]]
[[ -f "$full/.agents/skills/antigravity-code-review/scripts/fingerprint-target.ps1" ]]
[[ -f "$full/.harness/reviewers.json" ]]
grep -Fq '"skip_permissions": true' "$full/.harness/reviewers.json"
grep -Fq '"target_mutation_policy": "detect-and-block"' "$full/.harness/reviewers.json"
jq -e '
  .task_leads.captain.provider.kind == "codex" and
  .task_leads.captain.provider.model == "gpt-5.6-terra" and
  .task_leads.captain.provider.effort == "high" and
  .task_leads.captain.runtime.sandbox == "workspace-write" and
  .task_leads.captain.lifecycle.reuse_across_tasks == false and
  .task_leads.captain.lifecycle.single_mutating_lead_per_git_worktree == true and
  .task_leads.captain.lifecycle.allow_parallel_isolated_worktrees == true and
  .profiles["captain-lead-orchestration"].supervisor == "current-agent" and
  .profiles["captain-fleet-orchestration"].child_profile == "captain-lead-orchestration" and
  .profiles["captain-fleet-orchestration"].scheduling.strategy == "dependency-waves" and
  .profiles["captain-fleet-orchestration"].scheduling.max_parallel_leads == 3 and
  .profiles["captain-fleet-orchestration"].scheduling.parallel_isolation == "git-worktree" and
  .profiles["captain-fleet-orchestration"].integration.owner == "current-agent" and
  .reviewers.gpt.provider.kind == "codex" and
  .reviewers.gpt.provider.model == "gpt-5.6-terra" and
  .reviewers.gpt.runtime.sandbox == "read-only" and
  .reviewers.gpt.runtime.approval_policy == "never"
' "$full/.harness/reviewers.json" >/dev/null
[[ ! -e "$full/.harness/tasks/TSK-001" ]]

printf '{"consumer_model":"keep-me"}\n' >"$full/.harness/reviewers.json"
cp "$full/.harness/reviewers.json" "$temp/expected-reviewers.json"
"$installer" --target "$full" --profile full --force >/dev/null
cmp "$temp/expected-reviewers.json" "$full/.harness/reviewers.json"

full_force="$temp/full-force"
mkdir -p "$full_force"
"$installer" --target "$full_force" --profile full --force >/dev/null
grep -Fq '"skip_permissions": true' "$full_force/.harness/reviewers.json"
jq -e '
  .task_leads.captain.provider.model == "gpt-5.6-terra" and
  .task_leads.captain.provider.effort == "high" and
  .profiles["captain-lead-orchestration"].require_fresh_task_lead_for_new_task == true and
  .profiles["captain-fleet-orchestration"].integration.require_parent_integration_proof == true and
  .reviewers.gpt.provider.kind == "codex" and
  .reviewers.gpt.provider.model == "gpt-5.6-terra" and
  .reviewers.gpt.runtime.sandbox == "read-only" and
  .reviewers.gpt.runtime.approval_policy == "never"
' "$full_force/.harness/reviewers.json" >/dev/null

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

collision="$temp/collision"
mkdir -p "$collision/.agents/skills/project-overview" "$collision/.harness/skills/legacy"
printf 'consumer-owned skill\n' >"$collision/.agents/skills/project-overview/SKILL.md"
printf 'legacy harness skill\n' >"$collision/.harness/skills/legacy/SKILL.md"
"$installer" --target "$collision" --profile core >/dev/null
grep -Fxq 'consumer-owned skill' "$collision/.agents/skills/project-overview/SKILL.md"
[[ -f "$collision/.harness/skills/legacy/SKILL.md" ]]

"$installer" --target "$collision" --profile core --force >/dev/null
grep -Fq 'name: project-overview' "$collision/.agents/skills/project-overview/SKILL.md"
[[ ! -e "$collision/.harness/skills" ]]
skill_backup="$(find "$collision/.harness-backup" -path '*/.agents/skills/project-overview/SKILL.md' | head -n 1)"
legacy_backup="$(find "$collision/.harness-backup" -path '*/.harness/skills/legacy/SKILL.md' | head -n 1)"
[[ -n "$skill_backup" && -n "$legacy_backup" ]]
grep -Fxq 'consumer-owned skill' "$skill_backup"
grep -Fxq 'legacy harness skill' "$legacy_backup"

dry="$temp/dry"
mkdir -p "$dry"
"$installer" --target "$dry" --profile detected --dry-run >/dev/null
[[ ! -e "$dry/AGENTS.md" ]]
[[ ! -e "$dry/.harness" ]]
[[ ! -e "$dry/.agents" ]]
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
    bash -s <"$bootstrap" >/dev/null
)
[[ -f "$remote_target/AGENTS.md" ]]
[[ -f "$remote_target/.agents/skills/engineering-execution/SKILL.md" ]]
[[ -f "$remote_target/.agents/skills/project-overview/SKILL.md" ]]
[[ ! -e "$remote_target/.agents/skills/backend-drf" ]]
[[ -z "$(find "$bootstrap_tmp" -mindepth 1 -maxdepth 1 -print -quit)" ]]

echo "installer profiles, discovery layout, collision, migration, dry-run, and remote bootstrap modes passed"
