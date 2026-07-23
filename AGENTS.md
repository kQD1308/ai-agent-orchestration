# Agent Operating Guide

<!-- HARNESS:BEGIN -->
## Harness

This repository stores its engineering contract under `.harness/` and its
Codex-discoverable workflows under `.agents/skills/`.

Start with the requested outcome, then read `.harness/docs/WORKFLOW.md`. Load
other documents only when the workflow trigger applies; do not preload the
entire harness.

When the request concerns repository behavior, read the relevant parts of
`.harness/project-map.md` if it exists. Treat the map as orientation, then
verify affected workspaces, conventions, and commands against current evidence.

## Authority

- Answers, reviews, diagnoses, plans, and status reports are read-only unless
  the human explicitly asks for repository changes.
- A change request authorizes only the confirmed scope. Discovery does not
  authorize unrelated fixes or architecture changes.
- Pause for human judgment when product intent is ambiguous, alternatives have
  materially different consequences, an operation is difficult to recover,
  scope must widen, or validation would be weakened.

## Context Router

- Request shape and state transitions: `.harness/docs/WORKFLOW.md`
- Intake, task type, and decomposition: `.harness/docs/FEATURE_INTAKE.md`
- Human gates and safety rules: `.harness/docs/POLICIES.md`
- Change surface and dependency ownership: `.harness/docs/ARCHITECTURE.md`
- Implementation and maintainability contract: `.harness/docs/EXECUTION.md`
- Stack discovery and skill selection: `.harness/docs/SKILL_CONTRACT.md`
- Proof selection: `.harness/docs/TEST_MATRIX.md`
- Review and rejection rules: `.harness/docs/QUALITY.md`
- Progressive context retrieval: `.harness/docs/CONTEXT_RULES.md`

Use `project-overview` when repository orientation is missing or stale. Read
execution skills after the affected boundary and stack evidence are known.
Apply repository-local conventions before generic skill guidance.

## Execution Invariants

Before editing, state the observable outcome, affected boundary, proof path,
and applicable skill rules. Decompose work that has multiple independent
outcomes or cannot be reviewed and validated credibly in one task.

During implementation, preserve scope, keep file responsibilities explicit,
and stop when new evidence changes the approved direction. After implementation,
run behavior-appropriate proof and review the final diff against the execution
contract. A failed hard rule returns to execution and revalidation.

Use a working-context plan for bounded changes. Create one durable task plan
under `.harness/tasks/` only for work that spans sessions, coordinates dependent
slices, needs recovery steps, or cannot be resumed safely from the diff.

## Completion

Claim completion only when the requested outcome exists, relevant proof has
passed or its gap is explicit, review has no unresolved hard findings, durable
artifacts are current when required, and the final report states limitations
and unattempted work.
<!-- HARNESS:END -->
