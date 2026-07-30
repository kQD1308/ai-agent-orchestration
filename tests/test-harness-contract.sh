#!/usr/bin/env bash

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

fail() {
  echo "harness contract failed: $*" >&2
  exit 1
}

require() {
  local file=$1
  local text=$2
  grep -Fq -- "$text" "$root/$file" || fail "$file omits: $text"
}

for file in \
  AGENTS.md \
  .harness/docs/WORKFLOW.md \
  .harness/docs/FEATURE_INTAKE.md \
  .harness/docs/POLICIES.md \
  .harness/docs/ARCHITECTURE.md \
  .harness/docs/EXECUTION.md \
  .harness/docs/SKILL_CONTRACT.md \
  .harness/docs/TEST_MATRIX.md \
  .harness/docs/QUALITY.md \
  .harness/docs/CONTEXT_RULES.md; do
  [[ -f "$root/$file" ]] || fail "missing core file: $file"
done

require AGENTS.md 'other documents only when the workflow trigger applies'
require AGENTS.md '<!-- HARNESS:BEGIN -->'
require AGENTS.md '<!-- HARNESS:END -->'
require AGENTS.md '.harness/project-map.md'
require AGENTS.md '.agents/skills/'
require .harness/docs/WORKFLOW.md 'changes-required -> execute -> validate -> review'
require .harness/docs/WORKFLOW.md 'Prefer vertical behavior slices'
require .harness/docs/WORKFLOW.md 'project-overview'
require .harness/docs/WORKFLOW.md '## Human Feedback And Correction Loop'
require .harness/docs/WORKFLOW.md 'Promote them only after human confirmation'
require .harness/docs/WORKFLOW.md 'reclassify the work as durable and create one before'
require .harness/docs/POLICIES.md '## Human Corrections During Active Work'
require .harness/docs/POLICIES.md '## Decision Promotion At Closeout'
require .harness/docs/CONTEXT_RULES.md 'A project map accelerates discovery'
require .harness/docs/SKILL_CONTRACT.md 'Use `brainstorming` for read-only problem framing'
require .harness/docs/EXECUTION.md 'Task Execution Contract'
require .harness/docs/EXECUTION.md 'File length is a review trigger'
require .harness/docs/EXECUTION.md 'Capture explicit human corrections'
require .harness/docs/SKILL_CONTRACT.md 'Confidence: high | medium | low'
require .harness/docs/SKILL_CONTRACT.md 'Merely naming or reading a skill does'
require .harness/docs/QUALITY.md '`approved`'
require .harness/docs/QUALITY.md '`changes-required`'
require .harness/docs/QUALITY.md '`blocked`'
require .harness/templates/plan.md '## File Responsibilities'
require .harness/templates/plan.md '## Task Execution Contract'
require .harness/templates/plan.md '## Human Feedback And Corrections'
require .harness/templates/plan.md '## Decision Promotion Review'
require .harness/templates/initiative.md '## Child Tasks'
require .harness/templates/review-checklist.md '## Skill Compliance'

entry_words="$(awk '{ count += NF } END { print count }' \
  "$root/AGENTS.md" "$root/.harness/docs/WORKFLOW.md")"
[[ "$entry_words" -le 1800 ]] || fail "entry context is too large: $entry_words words"

if grep -R -n '/Users/' \
  "$root/AGENTS.md" "$root/.harness/docs" "$root/.agents/skills" \
  "$root/.harness/templates" "$root/.harness/reviewers.json"; then
  fail 'portable payload contains an absolute user path'
fi

if grep -R -n 'TODO' "$root/.agents/skills"; then
  fail 'skill payload contains unresolved TODO text'
fi

while IFS= read -r skill_file; do
  directory="$(basename "$(dirname "$skill_file")")"
  first_line="$(sed -n '1p' "$skill_file")"
  name="$(sed -n '2s/^name: //p' "$skill_file")"
  description="$(sed -n '3s/^description: //p' "$skill_file")"
  [[ "$first_line" == '---' ]] || fail "$skill_file lacks YAML frontmatter"
  [[ "$name" == "$directory" ]] || fail "$skill_file name '$name' does not match '$directory'"
  [[ -n "$description" ]] || fail "$skill_file lacks a description"
done < <(find "$root/.agents/skills" -mindepth 2 -maxdepth 2 -name SKILL.md | LC_ALL=C sort)

for skill in backend-drf frontend-react mobile-react-native devops-k8s; do
  file=".agents/skills/$skill/SKILL.md"
  require "$file" '## Required Inputs'
  require "$file" '## MUST Rules'
  require "$file" '## SHOULD Rules'
  require "$file" '## Validation'
  require "$file" '## Reject When'
  require "$file" '## Output Contract'
done

for reference in \
  .agents/skills/frontend-react/references/react-vite-web-boilerplate.md \
  .agents/skills/mobile-react-native/references/expo-react-native.md \
  .agents/skills/devops-k8s/references/ci-cd-docker-k8s.md \
  .agents/skills/project-overview/references/project-map-contract.md; do
  [[ -f "$root/$reference" ]] || fail "missing skill reference: $reference"
done

for skill in engineering-execution code-review project-overview brainstorming backend-drf frontend-react mobile-react-native devops-k8s commit-code create-pr captain-lead-orchestration captain-fleet-orchestration antigravity-code-review cross-code-review; do
  [[ -f "$root/.agents/skills/$skill/SKILL.md" ]] || fail "router skill is missing: $skill"
done

require .agents/skills/engineering-execution/SKILL.md '../../../.harness/docs/EXECUTION.md'
require .agents/skills/code-review/SKILL.md '../../../.harness/docs/QUALITY.md'
require .agents/skills/project-overview/SKILL.md 'Remain read-only unless the human explicitly asks'
require .agents/skills/project-overview/SKILL.md 'references/project-map-contract.md'
require .agents/skills/code-review/SKILL.md 'Remain read-only unless the human explicitly requests fixes'
require .agents/skills/code-review/SKILL.md 'selected skills'
require .agents/skills/code-review/SKILL.md 'If there are no findings, say so explicitly'
require .agents/skills/brainstorming/SKILL.md 'Remain read-only'
require .agents/skills/brainstorming/SKILL.md 'never edit files'
require .agents/skills/brainstorming/SKILL.md 'Steelman the strongest case'
require .agents/skills/brainstorming/SKILL.md 'End with the concrete decision'
require .agents/skills/captain-lead-orchestration/SKILL.md '.harness/templates/task-lead-brief.md'
require .agents/skills/captain-lead-orchestration/SKILL.md 'gpt-5.6-terra'
require .agents/skills/captain-lead-orchestration/SKILL.md 'single mutating task lead'
require .agents/skills/captain-lead-orchestration/SKILL.md 'The task lead cannot close the parent'
require .agents/skills/captain-lead-orchestration/agents/openai.yaml 'allow_implicit_invocation: false'
require .agents/skills/captain-fleet-orchestration/SKILL.md '.harness/templates/fleet-plan.md'
require .agents/skills/captain-fleet-orchestration/SKILL.md 'downstream critical path'
require .agents/skills/captain-fleet-orchestration/SKILL.md 'parallel-isolated'
require .agents/skills/captain-fleet-orchestration/SKILL.md 'Create a new Terra High lead for every new child task'
require .agents/skills/captain-fleet-orchestration/SKILL.md 'Do not commit, merge, rebase, or cherry-pick'
require .agents/skills/captain-fleet-orchestration/agents/openai.yaml 'allow_implicit_invocation: false'
require .harness/templates/task-lead-brief.md 'Correlation token'
require .harness/templates/task-lead-brief.md 'Do not create another lead'
require .harness/templates/fleet-plan.md '## Dependency Graph'
require .harness/templates/fleet-plan.md '## Integration Queue'
require .agents/skills/antigravity-code-review/SKILL.md '.harness/reviewers.json'
require .agents/skills/antigravity-code-review/SKILL.md 'review-only by instruction rather than OS enforcement'
require .agents/skills/antigravity-code-review/SKILL.md 'contain exactly one unique logical reviewer'
require .agents/skills/antigravity-code-review/SKILL.md 'unsupported-provider'
require .agents/skills/antigravity-code-review/SKILL.md 'scripts/fingerprint-target.sh'
require .agents/skills/antigravity-code-review/SKILL.md 'scripts/fingerprint-target.ps1'
require .agents/skills/antigravity-code-review/SKILL.md 'Never ask the reviewer to write a file'
require .agents/skills/antigravity-code-review/SKILL.md '--dangerously-skip-permissions'
require .agents/skills/cross-code-review/SKILL.md 'Never use majority voting'
require .agents/skills/cross-code-review/SKILL.md 'references/synthesis-contract.md'
require .agents/skills/cross-code-review/SKILL.md 'Targeted Rebuttal Round'
require .agents/skills/cross-code-review/SKILL.md 'skip_permissions'
require .agents/skills/cross-code-review/SKILL.md '--ask-for-approval never'
require .agents/skills/cross-code-review/SKILL.md 'Windows PowerShell 5.1'
require .agents/skills/captain-lead-orchestration/SKILL.md 'Windows PowerShell 5.1'
require .agents/skills/captain-fleet-orchestration/SKILL.md 'Windows PowerShell 5.1'
require .agents/skills/cross-code-review/references/synthesis-contract.md 'max_rounds'
require .agents/skills/cross-code-review/references/synthesis-contract.md 'explicit repository root'
require .agents/skills/cross-code-review/references/synthesis-contract.md '## Target Stability Gate'
require .agents/skills/cross-code-review/references/synthesis-contract.md 'immediately before the final verdict'
require .agents/skills/cross-code-review/references/rebuttal-brief.md 'debate_round'
require .agents/skills/cross-code-review/references/rebuttal-brief.md 'target_fingerprint_algorithm=git-review-target-v1'
require .harness/docs/SKILL_CONTRACT.md '`antigravity-code-review`'
require .harness/docs/SKILL_CONTRACT.md '`cross-code-review`'
require .harness/docs/SKILL_CONTRACT.md 'PowerShell 5.1 and PowerShell 7'
require .harness/reviewers.json '"gemini-3.6-flash-high"'
require .harness/reviewers.json '"gpt-5.6-terra"'
require .harness/reviewers.json '"workspace-write"'
require .harness/reviewers.json '"reuse_across_tasks": false'
require .harness/reviewers.json '"skip_permissions": true'
require .harness/reviewers.json '"target_mutation_policy": "detect-and-block"'
require .harness/reviewers.json '"sandbox": "read-only"'
require .harness/reviewers.json '"approval_policy": "never"'
require .harness/reviewers.json '"targeted-rebuttal"'
require .harness/reviewers.json '"max_rounds": 1'
jq -e '
  .task_leads.captain.enabled == true and
  .task_leads.captain.workspace == "current-repository" and
  .task_leads.captain.provider.kind == "codex" and
  .task_leads.captain.provider.model == "gpt-5.6-terra" and
  .task_leads.captain.provider.effort == "high" and
  .task_leads.captain.runtime.sandbox == "workspace-write" and
  .task_leads.captain.runtime.approval_policy == "never" and
  .task_leads.captain.lifecycle.reuse_within_task == true and
  .task_leads.captain.lifecycle.reuse_across_tasks == false and
  .task_leads.captain.lifecycle.allow_nested_leads == false and
  .task_leads.captain.lifecycle.fleet_workspace_override == "validated-git-worktree" and
  .task_leads.captain.lifecycle.single_mutating_lead_per_git_worktree == true and
  .task_leads.captain.lifecycle.allow_parallel_isolated_worktrees == true and
  .profiles["captain-lead-orchestration"].dispatch == "single" and
  .profiles["captain-lead-orchestration"].supervisor == "current-agent" and
  .profiles["captain-lead-orchestration"].require_fresh_task_lead_for_new_task == true and
  .profiles["captain-fleet-orchestration"].child_profile == "captain-lead-orchestration" and
  .profiles["captain-fleet-orchestration"].dispatcher == "current-agent" and
  .profiles["captain-fleet-orchestration"].scheduling.strategy == "dependency-waves" and
  .profiles["captain-fleet-orchestration"].scheduling.max_parallel_leads == 3 and
  .profiles["captain-fleet-orchestration"].scheduling.parallel_isolation == "git-worktree" and
  .profiles["captain-fleet-orchestration"].scheduling.on_overlap == "serialize" and
  .profiles["captain-fleet-orchestration"].scheduling.on_cycle == "blocked" and
  .profiles["captain-fleet-orchestration"].integration.owner == "current-agent" and
  .profiles["captain-fleet-orchestration"].integration.git_history_mutation == "explicit-only" and
  .profiles["captain-fleet-orchestration"].integration.require_child_review == true and
  .profiles["captain-fleet-orchestration"].integration.require_parent_integration_proof == true and
  .reviewers.gpt.provider.kind == "codex" and
  .reviewers.gpt.provider.model == "gpt-5.6-terra" and
  .reviewers.gpt.runtime.sandbox == "read-only" and
  .reviewers.gpt.runtime.approval_policy == "never"
' "$root/.harness/reviewers.json" >/dev/null || fail 'Codex reviewer defaults are invalid'
require .harness/templates/reviewer-brief.md 'Target fingerprint'
require .harness/templates/reviewer-brief.md 'Target fingerprint command'
require .harness/templates/reviewer-brief.md 'review_package_id'
require .harness/templates/reviewer-brief.md 'repository_root={{repository_root}}'
require .harness/templates/reviewer-brief.md 'target_fingerprint_algorithm=git-review-target-v1'
[[ ! -e "$root/.harness/skills" ]] || fail 'legacy .harness/skills payload still exists'

fingerprint_script="$root/.agents/skills/antigravity-code-review/scripts/fingerprint-target.sh"
fingerprint_powershell_script="$root/.agents/skills/antigravity-code-review/scripts/fingerprint-target.ps1"
[[ -x "$fingerprint_script" ]] || fail 'target fingerprint helper is missing or not executable'
[[ -f "$fingerprint_powershell_script" ]] || fail 'PowerShell target fingerprint helper is missing'
bash -n "$fingerprint_script"
grep -Fq 'git-review-target-v1' "$fingerprint_powershell_script" || \
  fail 'PowerShell target fingerprint helper lacks the canonical algorithm marker'

fingerprint_temp="$(mktemp -d)"
trap 'rm -rf "$fingerprint_temp"' EXIT
git -C "$fingerprint_temp" init -q
git -C "$fingerprint_temp" config user.name 'Harness Test'
git -C "$fingerprint_temp" config user.email 'harness@example.invalid'
git -C "$fingerprint_temp" config commit.gpgsign false
printf 'tracked.txt diff=fingerprint-textconv\n' >"$fingerprint_temp/.gitattributes"
printf 'base\n' >"$fingerprint_temp/tracked.txt"
git -C "$fingerprint_temp" add .gitattributes tracked.txt
git -C "$fingerprint_temp" commit -qm 'base'
fingerprint_base="$(git -C "$fingerprint_temp" rev-parse HEAD)"

clean_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")"
[[ "$clean_fingerprint" == "$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")" ]] || \
  fail 'working-tree fingerprint is not reproducible'

git -C "$fingerprint_temp" config diff.external false
printf 'external-driver-a\n' >"$fingerprint_temp/tracked.txt"
if ! external_driver_a="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")"; then
  fail 'external diff driver was executed for a working-tree fingerprint'
fi
printf 'external-driver-b\n' >"$fingerprint_temp/tracked.txt"
if ! external_driver_b="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")"; then
  fail 'external diff driver was executed after tracked content changed'
fi
[[ "$external_driver_a" != "$external_driver_b" ]] || \
  fail 'external diff driver hid a tracked content change'
git -C "$fingerprint_temp" config --unset diff.external

git -C "$fingerprint_temp" config diff.fingerprint-textconv.textconv false
printf 'textconv-a\n' >"$fingerprint_temp/tracked.txt"
if ! textconv_a="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")"; then
  fail 'textconv driver was executed for a working-tree fingerprint'
fi
printf 'textconv-b\n' >"$fingerprint_temp/tracked.txt"
if ! textconv_b="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")"; then
  fail 'textconv driver was executed after tracked content changed'
fi
[[ "$textconv_a" != "$textconv_b" ]] || fail 'textconv driver hid a tracked content change'
git -C "$fingerprint_temp" config --unset diff.fingerprint-textconv.textconv
printf 'base\n' >"$fingerprint_temp/tracked.txt"

printf 'unstaged\n' >>"$fingerprint_temp/tracked.txt"
unstaged_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")"
[[ "$unstaged_fingerprint" != "$clean_fingerprint" ]] || fail 'unstaged content did not change fingerprint'

git -C "$fingerprint_temp" add tracked.txt
staged_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")"
[[ "$staged_fingerprint" == "$unstaged_fingerprint" ]] || fail 'staging changed the target content fingerprint'

printf 'untracked\n' >"$fingerprint_temp/untracked.txt"
untracked_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")"
[[ "$untracked_fingerprint" != "$staged_fingerprint" ]] || fail 'untracked content did not change fingerprint'
chmod +x "$fingerprint_temp/untracked.txt"
executable_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")"
[[ "$executable_fingerprint" != "$untracked_fingerprint" ]] || fail 'untracked mode did not change fingerprint'
printf 'mutated\n' >>"$fingerprint_temp/untracked.txt"
[[ "$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base")" != "$executable_fingerprint" ]] || \
  fail 'untracked mutation did not change fingerprint'

git -C "$fingerprint_temp" add untracked.txt
git -C "$fingerprint_temp" commit -qm 'head'
fingerprint_head="$(git -C "$fingerprint_temp" rev-parse HEAD)"
range_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base" --head "$fingerprint_head")"
git -C "$fingerprint_temp" config diff.external false
git -C "$fingerprint_temp" config diff.fingerprint-textconv.textconv false
if ! configured_range_fingerprint="$($fingerprint_script \
  --repository "$fingerprint_temp" --base "$fingerprint_base" --head "$fingerprint_head")"; then
  fail 'external diff or textconv driver was executed for a commit-range fingerprint'
fi
git -C "$fingerprint_temp" config --unset diff.external
git -C "$fingerprint_temp" config --unset diff.fingerprint-textconv.textconv
[[ "$configured_range_fingerprint" == "$range_fingerprint" ]] || \
  fail 'external diff configuration changed a commit-range fingerprint'
printf 'ignored for commit range\n' >"$fingerprint_temp/working-tree-only.txt"
[[ "$range_fingerprint" == "$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_base" --head "$fingerprint_head")" ]] || \
  fail 'commit-range fingerprint included working-tree content'

git -C "$fingerprint_temp" config core.filemode false
tracked_mode_before="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_head")"
chmod +x "$fingerprint_temp/tracked.txt"
tracked_mode_after="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_head")"
[[ "$tracked_mode_after" != "$tracked_mode_before" ]] || \
  fail 'tracked mode did not change fingerprint when core.filemode=false'
chmod -x "$fingerprint_temp/tracked.txt"

submodule_source="$fingerprint_temp/.git/fingerprint-submodule-source"
git -C "$fingerprint_temp" init -q "$submodule_source"
git -C "$submodule_source" config user.name 'Harness Test'
git -C "$submodule_source" config user.email 'harness@example.invalid'
git -C "$submodule_source" config commit.gpgsign false
printf 'clean\n' >"$submodule_source/state.txt"
git -C "$submodule_source" add state.txt
git -C "$submodule_source" commit -qm 'initial'
git -c protocol.file.allow=always -C "$fingerprint_temp" \
  submodule add -q "$submodule_source" dependency
git -C "$fingerprint_temp" commit -qm 'add submodule'
fingerprint_head="$(git -C "$fingerprint_temp" rev-parse HEAD)"
dirty_submodule_error="$fingerprint_temp/.git/dirty-submodule.err"
printf 'dirty-a\n' >"$fingerprint_temp/dependency/state.txt"
if "$fingerprint_script" --repository "$fingerprint_temp" \
  --base "$fingerprint_head" > /dev/null 2>"$dirty_submodule_error"; then
  fail 'first dirty submodule state was fingerprinted'
fi
grep -Fq 'Dirty submodules are not supported' "$dirty_submodule_error" || \
  fail 'dirty submodule rejection did not explain the unsupported state'
printf 'dirty-b\n' >"$fingerprint_temp/dependency/state.txt"
if "$fingerprint_script" --repository "$fingerprint_temp" \
  --base "$fingerprint_head" > /dev/null 2>"$dirty_submodule_error"; then
  fail 'second dirty submodule state was fingerprinted'
fi
printf 'clean\n' >"$fingerprint_temp/dependency/state.txt"
clean_submodule_fingerprint="$($fingerprint_script \
  --repository "$fingerprint_temp" --base "$fingerprint_head")"
[[ -n "$clean_submodule_fingerprint" ]] || fail 'clean submodule could not be fingerprinted'

printf 'external-a\nexternal-b\nexternal-dir/\n' >>"$fingerprint_temp/.git/info/exclude"
printf 'same external content\n' >"$fingerprint_temp/external-a"
printf 'same external content\n' >"$fingerprint_temp/external-b"
mkdir -p "$fingerprint_temp/external-dir"
ln -s external-a "$fingerprint_temp/link"
link_a_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_head")"
rm "$fingerprint_temp/link"
ln -s external-b "$fingerprint_temp/link"
link_b_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_head")"
[[ "$link_a_fingerprint" != "$link_b_fingerprint" ]] || fail 'symlink retarget did not change fingerprint'
printf 'changed external content\n' >"$fingerprint_temp/external-b"
[[ "$link_b_fingerprint" == "$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_head")" ]] || \
  fail 'external symlink target content changed fingerprint'
rm "$fingerprint_temp/link"
ln -s $'external-b\n' "$fingerprint_temp/link"
newline_link_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_head")"
[[ "$newline_link_fingerprint" != "$link_b_fingerprint" ]] || \
  fail 'trailing newline in symlink target did not change fingerprint'
ln -s external-a "$fingerprint_temp/--help"
option_link_a_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_head")"
rm "$fingerprint_temp/--help"
ln -s external-b "$fingerprint_temp/--help"
option_link_b_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_head")"
[[ "$option_link_a_fingerprint" != "$option_link_b_fingerprint" ]] || \
  fail 'option-like symlink retarget did not change fingerprint'
ln -s external-dir "$fingerprint_temp/directory-link"
ln -s missing-target "$fingerprint_temp/dangling-link"
directory_link_fingerprint="$($fingerprint_script --repository "$fingerprint_temp" --base "$fingerprint_head")"
[[ -n "$directory_link_fingerprint" ]] || fail 'directory or dangling symlink could not be fingerprinted'

while IFS= read -r metadata; do
  skill="$(basename "$(dirname "$(dirname "$metadata")")")"
  grep -Fq -- "\$$skill" "$metadata" || fail "$metadata default prompt does not mention \$$skill"
done < <(find "$root/.agents/skills" -path '*/agents/openai.yaml' | LC_ALL=C sort)

echo "harness docs and skills contract passed: entry_words=$entry_words"
