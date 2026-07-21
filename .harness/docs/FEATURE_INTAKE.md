# Task Intake

Use intake to choose the smallest credible workflow without silently consuming
important assumptions. The human provides intent; the harness classifies the
request.

## Classification Axes

Classify each axis independently:

1. Request mode.
2. Engineering task type, when code or repository behavior will change.
3. Work shape and decomposition need.
4. Affected boundary and likely stack.
5. Human-judgment triggers.
6. Required proof strength.

## Request Modes

| Mode | Use when | Mutation authority |
| --- | --- | --- |
| `advisory` | Answer, explanation, diagnosis, design discussion, or plan | Read-only |
| `review` | Inspect a diff, artifact, behavior, or implementation | Read-only unless fixes are explicitly requested |
| `implementation` | Change code, docs, tests, or repository behavior | Confirmed task scope |
| `operation` | Run or change build, release, deployment, runtime, or environment behavior | Confirmed operational scope |

## Engineering Task Types

| Type | Framing requirement |
| --- | --- |
| `feature` | Observable behavior, included scope, non-goals, acceptance criteria |
| `bugfix` | Reproduction or failure evidence, expected behavior, regression proof |
| `refactor` | Unchanged contract, responsibility problem, stability proof |
| `infra-ops` | Environment, rollout, rollback, operational proof |
| `docs-tooling` | Intended consumer, authority boundary, consistency or executable contract proof |

Advisory and review requests do not need to be forced into an engineering task
type when no mutation is requested.

## Work Shapes

### Bounded

Use when the outcome is cohesive, can finish in the current session, can be
reviewed from the diff, and has a credible focused proof path. Keep the plan in
working context.

### Durable

Use one tracked task plan when work spans sessions or agents, has meaningful
dependencies, needs recovery steps, or cannot be resumed safely from the diff.

### Decomposed Parent

Create a parent and child tasks when the request has multiple independently
valuable outcomes, multiple primary owners, ordered rollout boundaries, or no
credible single-pass review and validation path.

## Child Task Quality

Each child task must have:

- One observable outcome.
- One primary boundary and owner.
- Explicit scope and non-goals.
- Dependencies and rollback boundary.
- Acceptance criteria and independent proof.
- One primary stack skill, with at most one supporting skill when necessary.

Prefer vertical behavior slices. Foundation work is a separate task only when
it creates a real prerequisite with its own contract and proof.

## Risk And Judgment Triggers

Surface flags for auth, authorization, data migration or loss, audit/security,
public contracts, external systems, multi-layer behavior, production paths,
weak proof, and difficult recovery.

Flags inform human judgment and proof; they do not automatically require task
artifacts or broad context. Human confirmation is required when intent,
architecture direction, authority, rollback, or validation strength is not
already explicit.

## Intake Output

At the end of intake, record or state:

```text
Request Mode:
Task Type:
Observable Outcome:
Work Shape: bounded | durable | decomposed-parent
Primary Boundary:
Likely Stack:
Decomposition Decision:
Human Judgment Decision:
Proof Decision:
Unknowns:
Next State:
```

Do not create a durable artifact solely to store this output for a bounded task.
