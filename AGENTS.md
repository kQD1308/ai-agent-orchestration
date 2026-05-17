# Agent Operating Guide

This repository stores a reusable single-agent harness under `.harness/`.

The current job of the agent is to follow that harness: classify each request,
surface missing assumptions, debate important tradeoffs with the human,
confirm the framing, and only then proceed to analysis, planning, execution,
and validation.

## Source Of Truth

Read in this order:

1. `README.md` for repository purpose and status.
2. `.harness/docs/HARNESS.md` for the human-agent operating model.
3. `.harness/docs/WORKFLOW.md` for the execution state machine.
4. The user request, spec, logs, or failing artifact, when one exists.
5. `.harness/docs/FEATURE_INTAKE.md` before turning the request into work.
6. `.harness/docs/POLICIES.md` for guardrails and confirmation rules.
7. `.harness/docs/ARCHITECTURE.md` before non-trivial analysis or edits.
8. `.harness/docs/SKILL_CONTRACT.md` to resolve the primary and supporting skills.
9. The matching specialized `SKILL.md` in `.harness/skills/`.
10. `.harness/docs/TEST_MATRIX.md` and `.harness/docs/QUALITY.md` before closing work.

Use `.harness/templates/` and `.harness/tasks/` when the task needs written artifacts.

## Task Loop

For every task:

1. Classify the request with `.harness/docs/FEATURE_INTAKE.md`.
2. State the current assumptions, missing information, and likely tradeoffs.
3. Use `.harness/docs/POLICIES.md` to determine what must be clarified or confirmed.
4. Confirm task framing with the human before consuming unclear assumptions.
5. Identify the affected architecture layer, stack, and execution path.
6. Use `.harness/docs/SKILL_CONTRACT.md` to resolve the primary and supporting skills.
7. Read the selected specialized skill before execution.
8. Work only inside the selected lane: `tiny`, `normal`, or `high-risk`.
9. Use a `story` step for feature work and behavior-shaping changes.
10. For non-trivial work, create or update the relevant task artifacts.
11. Validate using the selected skill and `.harness/docs/TEST_MATRIX.md`.
12. Before finishing, ask:
   - Did The Source Of Truth Change?
   - Did Validation Expectations Change?
   - Did Architecture Guidance Change?
   - Did We Discover A Repeated Failure Pattern?
   - Does The Next Agent Need A Clearer Instruction?

## Harness Change Policy

Agents may update directly:

- Task-level artifacts under `.harness/tasks/`
- Validation notes and evidence
- Small clarifications tied to the current task
- Stack-specific guidance that is clearly incomplete or incorrect

Agents should ask for human confirmation before:

- Changing workflow stages
- Changing policy or risk classification rules
- Changing source-of-truth order
- Replacing skill-selection logic
- Changing architecture direction for the repository

## Done Definition

A task is done only when:

- The requested change is complete or the blocker is documented
- Relevant validation was run, or the gap is explained clearly
- Residual risk or unverified assumptions are explicit
- Affected task artifacts and decisions are current
- The final response says what changed and what was not attempted
