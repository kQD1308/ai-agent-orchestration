# Harness

This repository stores a reusable single-agent harness that helps humans and
agents turn engineering requests into scoped, validated work.

The app is what users touch. The harness is what the agent follows.

## Mental Model

```text
Human Intent
  -> Task Intake
  -> Classification
  -> Clarify And Debate
  -> Confirm Framing
  -> Architecture Analysis
  -> Story When Needed
  -> Execution
  -> Validation Proof
  -> Harness Delta
  -> Next Intent
```

Every task has two possible outputs:

1. Product Delta: code changes, UI changes, tests, API updates, or operational changes.
2. Harness Delta: docs, templates, skills, validation rules, or decision records that make the next task easier.

## Harness Scope

This harness includes:

- Agent entrypoint
- Task classification and workflow rules
- Architecture discovery guidance
- Stack-specific skills
- Reusable templates
- Task-level evidence structure
- Decision records

This harness deliberately excludes:

- Runtime automation or orchestration services
- CI-enforced harness gates
- Project-specific source scaffolding
- Locked stack assumptions
- Validation commands that do not exist yet

Those should appear only when the work actually needs them.

## Source Hierarchy

```text
User Request, Spec, Logs, Or Failing Artifact
  Input Material For The Current Task

.harness/docs/*
  Shared Workflow, Policies, And Execution Rules

.harness/skills/*
  Stack-Specific Guidance For Analysis, Execution, And Validation

.harness/tasks/*
  Task-Level Artifacts And Working Evidence

.harness/decisions/*
  Long-Lived Decisions And Repeated Lessons
```

Before implementation, the harness defines how work should be framed and
validated. After implementation, task artifacts and validation evidence become
the living record of what happened.

Skill routing lives under `.harness/docs/SKILL_CONTRACT.md`. Specialized execution
guidance lives under `.harness/skills/*/SKILL.md`.

## Task Artifact Layout

When a task needs written artifacts, store them under `.harness/tasks/TSK-xxx/`.

Typical structure:

```text
.harness/tasks/
  TSK-001/
    task-intake.md
    story.md                # only when Needs Story = yes
    plan.md
    test-evidence.md
    review-checklist.md
```

These files should be created from `.harness/templates/` and only when the task
actually needs them.

## Intake Lifecycle

Every incoming request should move through this loop:

```text
Raw Request
  -> Classify Task Type, Stack, And Risk
  -> Surface Missing Assumptions
  -> Debate Important Tradeoffs
  -> Confirm Framing
  -> Analyze The Code Path
  -> Create Story Only When Needed
  -> Plan And Execute
  -> Validate
  -> Review
  -> Capture Harness Friction
```

Not every request needs the same ceremony:

- Feature work usually needs `story`.
- Bug fixes usually need clearer expected behavior and proof of correction.
- Refactors usually need unchanged behavior called out explicitly.
- Infra and operational work usually need rollout and rollback clarity.

## Growth Rule

The harness should grow from friction.

When the agent is confused, repeats manual reasoning, finds a missing
validation rule, sees a recurring failure pattern, or needs a better template,
it should either improve the harness directly or record the gap for follow-up.

## Validation Ladder

The expected validation ladder is:

```text
Quick Proof
  Lint, Build, Unit Checks, Or Narrow Manual Verification

Focused Proof
  Feature-Specific, Integration, Or Flow-Level Checks

Operational Proof
  Deployment, Environment, Or Release-Path Verification
```

The agent must not claim stronger proof than what was actually run.
