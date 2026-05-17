# Workflow

Use this workflow for engineering tasks across feature work, bug fixes,
refactors, and operational changes.

## States

1. `intake`
2. `classify`
3. `clarify-debate`
4. `confirm`
5. `analyze`
6. `story` (conditional)
7. `plan`
8. `execute`
9. `validate`
10. `review`
11. `close`

## Expectations

- `intake`: capture the raw request, visible constraints, and desired outcome.
- `classify`: identify task type, likely stack, and risk lane.
- `clarify-debate`: surface missing information, assumptions, and tradeoffs.
- `confirm`: get human confirmation on task framing before deeper execution.
- `analyze`: inspect the codebase, architecture layer, and execution path.
- `story`: define scope and expected behavior for feature-like changes.
- `plan`: write a short execution plan before editing. If the work is too large,
  crosses multiple boundaries, or cannot be validated credibly in one pass,
  decompose it into smaller task slices first.
- `execute`: make the smallest change that solves the task.
- `validate`: run the relevant checks and record evidence.
- `review`: inspect for regressions, policy compliance, and missing follow-up work.
- `close`: summarize the result, evidence, and remaining risk.

## Conditional Rules

- `story` is required for feature work or behavior-shaping changes.
- `story` is usually skipped for bug fixes, small refactors, and operational tweaks.
- `confirm` is the default for non-trivial tasks and should only be skipped for
  tiny, unambiguous edits.
- Tiny wording or formatting changes can skip a written plan if the user
  explicitly wants a quick edit.
- Large, multi-boundary, or hard-to-validate work should be decomposed before
  execution. Each slice should have one primary boundary, a narrow scope, and
  its own validation path.
- High-risk or multi-file changes should never skip `clarify-debate`, `confirm`,
  `plan`, or `validate`.
