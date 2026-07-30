# Policies

These policies apply unless explicit human direction changes an authorized
product or architecture choice. Safety and evidence claims cannot be weakened
silently.

## Core Rules

- Prefer the smallest coherent change that produces the accepted outcome.
- Preserve existing behavior and repository conventions outside confirmed scope.
- Do not edit unrelated files or bundle opportunistic cleanup.
- Discovery does not expand mutation authority.
- Do not invent product intent, environment facts, stack conventions, or proof results.
- Do not claim completion beyond executable or observable evidence.

## Human Judgment Gates

Pause before mutation when:

- Product behavior or acceptance criteria have materially different interpretations.
- Architecture direction or shared responsibility ownership must change.
- Scope must widen beyond the accepted outcome.
- An operation is destructive, irreversible, or difficult to recover.
- Schema, migration, deletion, auth, authorization, security, privacy, or public
  contract behavior is ambiguous.
- Validation must be removed, weakened, or replaced with materially weaker proof.
- Parent decomposition changes delivery scope, sequencing, or product value.

Do not pause for ordinary implementation choices that repository conventions
and the execution contract can resolve.

## Decision Request Contract

When human judgment is required, present:

```text
Decision required
Recommended option and reason
Credible alternatives
Behavior, risk, and recovery impact
What continues after approval
```

Record lasting product or architecture decisions under `.harness/decisions/`.
Keep task-local choices in the durable task plan when one exists.

## Human Corrections During Active Work

When the human corrects or refines intent during execution, validation, or
review:

- Treat the newest explicit direction as authoritative within the authorized
  task scope.
- Stop affected work at a safe boundary before continuing the superseded path.
- Capture the directive, its outcome/scope/proof impact, the decision it
  supersedes, and its resolution in working context or the active durable plan.
- If the correction changes the accepted outcome, scope, execution direction,
  or proof and no durable task plan exists, reclassify the task as durable and
  create one before resuming.
- Update the accepted outcome, scope, plan, and proof path before resuming.
- Return to `clarify-confirm` when the correction leaves consequential
  ambiguity; otherwise return to `analyze` and replan the affected work.
- Rerun any validation and review whose evidence the correction invalidated.

Do not silently replace the earlier decision. Preserve enough history to show
which direction is current and why the implementation changed.

## Decision Promotion At Closeout

Review captured human corrections and task decisions before closing:

- Keep implementation details and task-local choices in the task record.
- Propose lasting product or architecture choices for promotion into
  `.harness/decisions/`.
- Propose reusable agent or process rules as changes to the appropriate Harness
  contract or repository instruction.

Ask for human confirmation before creating a promoted durable record unless the
human already explicitly requested that recording. Record whether each proposal
was promoted, kept task-local, or declined; do not promote temporary preferences
or incidental implementation details.

## Scope And Execution

- A feature cannot add capability outside accepted behavior.
- A bugfix should correct the root cause without redesigning adjacent systems.
- A refactor preserves its stated contract and cannot hide behavior changes.
- Infra work identifies environment, rollout, rollback, and proof boundaries.
- A new shared abstraction requires a clear owner and repeated or imminent reuse case.
- A failed hard execution or skill rule must return to implementation.

## Operational Safety

Ask before destructive file or Git operations, uncertain production changes,
schema or data-loss operations with unclear recovery, security-sensitive
behavior decisions, or validation weakening. Never treat local success as full
production proof.

## Closeout

Report the outcome, important changed surfaces, checks and results, skipped
proof and why, residual risk, decision-promotion results, durable decisions, and
unattempted work. A parent task cannot close until child outcomes and
integration proof are complete.
