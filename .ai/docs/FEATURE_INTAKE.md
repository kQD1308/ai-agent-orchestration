# Feature Intake

Every request enters the intake gate before analysis or implementation.

The human does not need to classify the task. The harness does.

## Intake Flow

```text
User Request
  -> Classify Task Type
  -> Identify Likely Stack
  -> Run Risk Checklist
  -> Choose Risk Lane
  -> Restate Assumptions And Unknowns
  -> Confirm Framing Before Deeper Execution
```

Do not jump from the raw request straight into code changes.

## Classification Order

Classify every request across these axes:

1. Task Type
2. Likely Stack
3. Risk Lane

## Task Types

Use task type to decide what kind of framing is needed before choosing the risk
lane.

| Type | Use When | Expected Handling |
| --- | --- | --- |
| Feature | Adding new behavior, screens, endpoints, or capabilities | Require `story`, confirm scope, define what is out of scope |
| Bugfix | Correcting behavior that is wrong today | Clarify expected behavior, focus on root cause and proof of correction |
| Refactor | Improving structure without intended behavior change | Define unchanged behavior, keep blast radius narrow, validate contract stability |
| Infra-Ops | Changing delivery, deployment, CI, runtime, or environment behavior | Identify environment, clarify rollout and rollback, use stronger confirmation when risk is high |

## Likely Stack

Identify the primary technical surface:

- Backend
- Frontend
- Mobile
- Infra
- Mixed

This determines which skill should be used after confirmation.

## Risk Lanes

### Tiny

Use for low-risk docs, copy, naming, or isolated one-file edits.

Requirements:

- May skip full written artifacts
- May use a short inline plan
- May skip explicit confirm only when the task is truly unambiguous
- Still record validation evidence when relevant

### Normal

Use for bounded work with controlled blast radius.

Requirements:

- Confirm framing before deeper execution
- Create a short plan
- Run relevant validation
- Use `story` only when the task type requires it

### High-Risk

Use when the work can affect security, data, public contracts, or production
behavior across multiple layers.

Requirements:

- Require explicit clarification and debate
- Require explicit confirm before execution
- Write a plan and risk note
- Require stronger validation evidence
- Record a decision when direction changes meaningfully

## Risk Checklist

Mark one flag for each item that applies:

| Risk Flag | Applies When The Work Touches |
| --- | --- |
| Auth | Login, logout, sessions, tokens, or identity flow |
| Authorization | Roles, permissions, tenancy, or access boundaries |
| Data Model | Schema, migration, deletion, retention, or uniqueness |
| Audit-Security | Sensitive data, auditability, privacy, or security controls |
| External System | Third-party services, queues, webhooks, or provider SDKs |
| Public Contract | API shape, user-visible behavior, or shared interface contract |
| Cross-Platform | Browser, mobile, desktop, shell, or platform-specific split |
| Existing Behavior | Already-implemented behavior with regression risk |
| Weak Proof | Missing or unclear validation around the affected area |
| Multi-Layer | More than one technical layer changes at once |
| Production Path | Deployment, runtime config, or release behavior |

## Classification Guidance

```text
0-1 Flags:
  Tiny or Normal, based on code impact

2-3 Flags:
  Normal with stronger validation

4+ Flags:
  High-Risk

Any hard gate:
  High-Risk unless the human explicitly narrows scope
```

Hard gates:

- Auth
- Authorization
- Data loss or migration
- Audit-Security
- External System behavior
- Removing or weakening validation requirements

## Output

At the end of intake, the agent should be able to say:

```text
Task Type: Bugfix
Likely Stack: Backend
Risk Lane: Normal
Unknowns: Expected error handling for expired session.
Needs Story: No
Next Step: Clarify and confirm before analysis.
```
