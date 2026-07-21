# Execution Plan: Harness Flow v2

## Status

- completed

## Outcome

Deliver a compact adaptive workflow with enforceable execution quality, evidence-based
skill selection, decomposition, review/fix loops, safe installation, and executable tests.

## Context

- `AGENTS.md`
- `.harness/docs/WORKFLOW.md`
- `.harness/docs/ARCHITECTURE.md`
- `.harness/docs/SKILL_CONTRACT.md`
- `.harness/docs/QUALITY.md`
- `.harness/skills/*/SKILL.md`
- `scripts/install-harness.sh`

## Scope

In scope:

- Workflow and policy contracts.
- Execution and maintainability rules.
- Skill routing and normalization.
- Adaptive task artifacts.
- Installer profiles and local-state ignore rules.
- Shell-based contract tests.

Out of scope:

- Agent-team runtime orchestration.
- Commands or database-backed task state.
- Project-specific source scaffolding.

## Architecture And File Responsibilities

- `AGENTS.md`: compact entrypoint and authority map.
- `.harness/docs/WORKFLOW.md`: canonical adaptive state machine.
- `.harness/docs/EXECUTION.md`: stack-neutral implementation quality contract.
- `.harness/docs/SKILL_CONTRACT.md`: evidence-based skill routing and composition.
- `.harness/docs/QUALITY.md`: review outcomes and return loop.
- `.harness/skills/`: concise core and stack-specific execution rules.
- `.harness/templates/`: durable parent/task planning and review evidence.
- `scripts/detect-skills.sh`: deterministic stack signal detection.
- `scripts/install-harness.sh`: profile-aware consumer installation.
- `scripts/validate-harness.sh` and `tests/`: executable repository contract.

## Stack Profile And Skills

- Affected workspace: harness source repository.
- Language/runtime: Markdown contracts and Bash tooling.
- Evidence: existing `.harness/`, `scripts/install-harness.sh`, and shell-based installer surface.
- Core skill: `engineering-execution` contract implemented and applied.
- Review skill: `code-review` contract implemented and applied.
- Supporting skill: system `skill-creator` guidance for skill metadata and validation.

## Approach

1. Replace the mandatory linear reading path with an adaptive request router.
2. Define decomposition, human judgment, durable memory, and proof independently.
3. Add a task execution contract that carries applicable skill rules into review.
4. Normalize skill metadata and remove non-portable assumptions.
5. Add core, detected, and full installation profiles with backup-safe overwrite.
6. Add fixtures and contract tests, then inspect the final diff and evidence.

## Risks And Recovery

- Keep changes documentation- and shell-owned; Git can revert individual groups cleanly.
- Preserve existing skill names so current references remain compatible.
- Installer overwrite must back up existing owned files before replacement.
- Detection remains advisory and emits evidence; uncertain stacks use core skills only.

## Progress

- [x] Intake, architecture direction, and scope confirmed.
- [x] Workflow and execution contracts implemented.
- [x] Skill routing and contracts implemented.
- [x] Installer and payload policy implemented.
- [x] Contract tests pass.
- [x] Review and evidence complete.

## Decisions

- 2026-07-21: Keep single-agent execution as the default and make specialist agents optional later.
- 2026-07-21: Treat durable memory, human judgment, decomposition, and proof strength as independent decisions.
- 2026-07-21: Track repository contracts; ignore only ephemeral local harness state.

## Validation

- `scripts/validate-harness.sh`: passed.
- Eight skill directories passed the system skill `quick_validate.py` validator.
- Stack-routing fixtures passed for unknown, Django, React, Expo, infra, and monorepo inputs.
- Installer core, detected, full, merge, repeated backup, and dry-run checks passed.
- `bash -n` and `git diff --check`: passed.
- `shellcheck`: not run because it is not installed in the environment.

## Result

- Flow v2 is implemented with adaptive request routing, independent work-shape
  decisions, decomposition, human judgment gates, execution and skill contracts,
  review/fix/revalidation, portable skills, profile-aware installation, and
  executable repository validation. Real-world agent compliance remains to be
  measured on representative consumer tasks.
