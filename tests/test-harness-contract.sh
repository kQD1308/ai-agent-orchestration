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
require .harness/docs/CONTEXT_RULES.md 'A project map accelerates discovery'
require .harness/docs/SKILL_CONTRACT.md 'Use `brainstorming` for read-only problem framing'
require .harness/docs/EXECUTION.md 'Task Execution Contract'
require .harness/docs/EXECUTION.md 'File length is a review trigger'
require .harness/docs/SKILL_CONTRACT.md 'Confidence: high | medium | low'
require .harness/docs/SKILL_CONTRACT.md 'Merely naming or reading a skill does'
require .harness/docs/QUALITY.md '`approved`'
require .harness/docs/QUALITY.md '`changes-required`'
require .harness/docs/QUALITY.md '`blocked`'
require .harness/templates/plan.md '## File Responsibilities'
require .harness/templates/plan.md '## Task Execution Contract'
require .harness/templates/initiative.md '## Child Tasks'
require .harness/templates/review-checklist.md '## Skill Compliance'

entry_words="$(awk '{ count += NF } END { print count }' \
  "$root/AGENTS.md" "$root/.harness/docs/WORKFLOW.md")"
[[ "$entry_words" -le 1800 ]] || fail "entry context is too large: $entry_words words"

if grep -R -n '/Users/' \
  "$root/AGENTS.md" "$root/.harness/docs" "$root/.agents/skills" "$root/.harness/templates"; then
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

for skill in engineering-execution code-review project-overview brainstorming backend-drf frontend-react mobile-react-native devops-k8s commit-code create-pr; do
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
[[ ! -e "$root/.harness/skills" ]] || fail 'legacy .harness/skills payload still exists'

while IFS= read -r metadata; do
  skill="$(basename "$(dirname "$(dirname "$metadata")")")"
  grep -Fq -- "\$$skill" "$metadata" || fail "$metadata default prompt does not mention \$$skill"
done < <(find "$root/.agents/skills" -path '*/agents/openai.yaml' | LC_ALL=C sort)

echo "harness docs and skills contract passed: entry_words=$entry_words"
