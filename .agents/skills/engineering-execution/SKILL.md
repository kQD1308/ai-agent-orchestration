---
name: engineering-execution
description: Enforce the repository's implementation quality contract for code, configuration, test, and behavior-changing documentation work. Use for every implementation task after the affected boundary is known, especially when planning file responsibilities, deciding decomposition, controlling scope, applying maintainability rules, and preparing validation and review evidence.
---

# Engineering Execution

Read `../../../.harness/docs/EXECUTION.md` before editing. Convert its applicable rules and
the primary stack skill's rules into the Task Execution Contract.

## Plan The Change

Record the observable outcome, primary boundary, files to change, responsibility
of each file, split/reuse decisions, proof path, and stop conditions. Return to
decomposition when one task still contains independent outcomes or owners.

## Execute

- Treat every applicable `MUST` as a completion gate.
- Preserve repository conventions and accepted scope.
- Keep new modules cohesive and dependency direction explicit.
- Inspect the diff after each coherent implementation group.
- Stop for scope, architecture, destructive-operation, or validation changes.

## Check Structure

Review changed modules for unrelated responsibilities, mixed boundaries,
duplication, hidden coupling, cyclic dependencies, difficult testing, and
unjustified abstraction. Treat file length as a trigger for that review, not as
proof that a split is automatically correct.

## Handoff

Before validation, provide the final changed-file responsibility map,
applicable-rule status, exceptions to `SHOULD` rules, and exact proof to run.
Do not hand off with an unresolved `MUST` rule.
