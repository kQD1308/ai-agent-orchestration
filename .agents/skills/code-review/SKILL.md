---
name: code-review
description: Review completed code changes for correctness, regressions, clean design, repository best practices, test quality, and compliance with the harness execution contract and selected skills. Use explicitly after an agent finishes a task, when asked whether a diff or branch is clean and ready, and as the mandatory harness review gate after implementation and validation. Remain read-only unless fixes are explicitly requested.
---

# Code Review

Read the applicable `AGENTS.md` files,
`../../../.harness/docs/QUALITY.md`, and the relevant workflow, execution,
project-map, and skill contracts. Review the accepted outcome, final diff,
changed and adjacent code, selected skills, and actual validation output.

## Establish The Review Target

- Remain read-only unless the human explicitly requests fixes.
- Prefer the review target named by the human. Otherwise inspect staged,
  unstaged, and untracked changes; when the worktree is clean, establish the
  branch comparison base from repository evidence rather than guessing.
- Reconstruct the accepted scope and non-goals from the request, active task
  plan when present, and current diff. Surface consequential ambiguity before
  judging intentional behavior as defective.
- Identify every skill whose rules apply to the changed boundaries. Inspect the
  skill body and task-relevant references, not only its description.

## Review Order

1. Find correctness, security, data, and regression failures.
2. Check scope and unintended behavior changes.
3. Check module ownership, dependencies, coupling, duplication, abstraction,
   error paths, and testability.
4. Verify applicable `MUST` and `SHOULD` skill rules.
5. Verify that proof exercises the behavior claimed complete.

## Review Dimensions

- Correct behavior, failure paths, boundary validation, security, privacy,
  compatibility, concurrency, and data integrity where relevant.
- Scope control, dead code, accidental churn, debug artifacts, stale comments,
  generated files, and unrelated refactors.
- Clear ownership, dependency direction, cohesive responsibilities,
  duplication, hidden coupling, unnecessary abstraction, naming, and local
  readability. Repository conventions override generic style preferences.
- Tests that exercise observable behavior and regression risk without coupling
  primarily to implementation details.
- Exact lint, type, test, build, integration, or operational evidence required
  by the changed behavior. Run non-destructive checks when feasible; never
  report inferred commands as executed.

Do not demand speculative refactors or personal style changes under the label
of clean code. A recommendation becomes a hard finding only when evidence shows
a correctness, maintainability, contract, or proof violation.

## Findings

Lead with findings ordered by severity and cite the affected file and line or
the narrowest behavior reference. For each hard finding, state the violated
contract, evidence, impact, required change, and revalidation. Keep optional
improvements separate and do not hide a hard failure under follow-up advice.

## Result

Return exactly one review state:

- `approved` when no hard finding remains.
- `changes-required` when implementation can correct a hard finding.
- `blocked` when authority or required proof is unavailable.

After changes, inspect the updated diff and validation again before approval.
If there are no findings, say so explicitly and still report test gaps,
unreviewed surfaces, and residual risk.
