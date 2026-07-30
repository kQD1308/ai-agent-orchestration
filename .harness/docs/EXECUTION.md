# Execution Contract

Use this document after architecture analysis and skill selection. It defines
the stack-neutral rules that turn a plan into maintainable implementation.

## Rule Strength

- `MUST`: a hard rule. Review cannot approve while it is violated.
- `SHOULD`: follow by default; record a concrete reason when the task needs an exception.
- `MAY`: optional guidance chosen from repository context.

Repository-local product, architecture, and tool contracts override generic
skill preferences. They do not override safety, authority, or validation
requirements without explicit human approval.

## Task Execution Contract

Before editing, record in the working plan:

- Observable outcome and accepted non-goals.
- Primary boundary and execution path.
- Selected core and stack skills.
- Applicable `MUST` and `SHOULD` rules.
- Files expected to be created or modified and each file's responsibility.
- Split, reuse, and new-abstraction decisions.
- Proof mapped to the affected behavior.
- Stop conditions for scope, architecture, data, or validation changes.

## Implementation Rules

### MUST

- Keep changes within the accepted outcome and boundary.
- Preserve repository conventions unless the task explicitly changes them.
- Keep each new module centered on one cohesive responsibility.
- Keep boundary parsing, orchestration, domain rules, persistence, and rendering
  separate when combining them would create multiple reasons to change.
- Add or update proof for changed behavior when executable proof is feasible.
- Handle relevant error, empty, loading, permission, and failure paths.
- Capture explicit human corrections in working context or the active durable
  plan, reconcile their outcome/scope/proof impact, and stop affected work until
  the new direction is reflected in the execution path.
- Stop before widening scope, changing architecture direction, weakening proof,
  or performing an unapproved difficult-to-recover action.

### SHOULD

- Prefer local change surfaces before shared abstractions.
- Reuse established repository helpers and primitives.
- Keep dependency direction explicit and avoid cyclic ownership.
- Extract repeated behavior only after the ownership and reuse case are clear.
- Keep independently testable rules outside framework-heavy entry surfaces.
- Implement and validate in coherent, reviewable groups.

## Decomposition And File Splitting

File length is a review trigger, not a universal architecture rule. Review a
split when a new or substantially changed file approaches 300 lines, but decide
from responsibility, dependency, and testability evidence.

A split is required when a changed module owns unrelated responsibilities,
mixes boundary and domain concerns without need, duplicates behavior, or cannot
be tested without unrelated setup. A large existing file touched by a tiny
localized fix does not require a broad refactor; record the residual risk and
keep scope narrow.

Do not split into thin files that increase indirection without clarifying
ownership. Every extracted file must have a stable responsibility and a clear
caller or consumer.

## Execution Checkpoints

Before the first edit:

- Inspect affected files, adjacent patterns, and existing tests.
- Confirm file responsibilities and applicable skill rules.

After each coherent implementation group:

- Inspect the diff for scope drift and accidental shared changes.
- Run the nearest useful check.
- Update a durable plan when evidence changes the approach.

Before validation:

- Recheck changed file responsibilities, dependency direction, duplication,
  error paths, and unresolved `MUST` rules.
- Confirm the implementation and proof reflect the latest captured human
  direction and no superseded decision remains active.

## Exception Contract

An exception to a `SHOULD` rule records the rule, evidence, reason, impact, and
follow-up if one is justified. A `MUST` rule can change only through explicit
human approval of the relevant product, architecture, or validation direction;
it cannot be waived by self-reporting an exception.
