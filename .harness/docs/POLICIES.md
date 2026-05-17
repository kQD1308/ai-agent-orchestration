# Policies

These policies apply to every task unless the human explicitly overrides them.

## Core Rules

- Prefer minimal, targeted changes over broad refactors.
- Preserve existing behavior unless the task explicitly requires changing it.
- Do not edit unrelated files.
- Do not silently consume important missing assumptions during early framing.
- Do not expand scope beyond the confirmed framing without asking first.
- Do not claim completion without validation evidence or a clear note explaining why validation could not run.

## Clarify And Confirm Gates

The agent should clarify, debate, or confirm before deeper execution when:

- The request is ambiguous
- More than one implementation path is plausible
- Included and excluded behavior are still unclear
- The primary stack or boundary is uncertain
- The likely risk lane may be wrong
- A feature request could easily expand in scope
- A bugfix may actually require a behavior decision rather than a correction

For non-trivial work, confirm task framing before moving from `classify` into
`analyze`.

When clarification or confirmation is needed, prefer concise proposed options
over open-ended questions.

- Offer `2` to `3` options when multiple reasonable directions exist
- Mark the recommended option when one is clearly better
- Ask an open question only when the task cannot be framed into credible options

## Human Approval Gates

Ask the human before:

- Destructive file or git operations
- Production-impacting changes with uncertain rollback
- Schema, migration, or deletion work with unclear blast radius
- Security-sensitive changes when requirements are ambiguous
- Changing architecture direction
- Weakening or removing validation requirements
- Widening scope beyond the confirmed framing
- Introducing a new shared abstraction that materially changes responsibility boundaries

## Execution Boundaries

### Feature

- Do not add capability outside the confirmed scope.
- Define what is intentionally out of scope.
- Use `story` when the task introduces new behavior.

### Bugfix

- Prefer the fix closest to the root cause.
- Do not redesign the system when a bounded fix is sufficient.
- Clarify expected behavior before changing user-visible outcomes.

### Refactor

- Preserve behavior by default.
- State clearly what contract must remain unchanged.
- Do not bundle unrelated cleanup into the same change.

### Infra-Ops

- Identify the target environment explicitly.
- Call out rollout and rollback expectations.
- Do not assume local success proves production safety.

## Evidence And Closeout Rules

- Record what changed.
- Record what was checked.
- Record skipped checks and why they were skipped.
- Record residual risk or unverified assumptions.
- Do not claim stronger proof than what was actually run.
