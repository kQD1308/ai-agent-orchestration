# Context Retrieval Rules

Agents need a map, not a preloaded manual. Start with `AGENTS.md` and
`WORKFLOW.md`. For repository work, use the relevant parts of
`.harness/project-map.md` when present, then retrieve the nearest product,
architecture, code, skill, and validation truth required by the current state.

## Progressive Retrieval

### Understand

Read the request, relevant project-map section when available, nearest product
contract or current behavior, affected entry surface, and existing proof. Verify
map claims that influence routing. Stop when the outcome and consequential
unknowns are clear.

### Analyze And Plan

Read adjacent implementation, architecture guidance, relevant decisions, and
the selected skill only after the affected boundary is known. For durable work,
read the active task plan; completed task history is not current authority.

### Implement

Read the files being changed and enough adjacent code to preserve local
patterns and dependency direction. Expand context when an actual boundary is
crossed, not because a generic lane requires more documents.

### Validate And Review

Read the accepted outcome, execution contract, final diff, existing checks,
and validation output. Load supporting skills only when the changed diff still
crosses that boundary.

## Retrieval Triggers

| Trigger | Additional context |
| --- | --- |
| Public or user-visible behavior | Product contract, consumers, compatibility proof, UI or E2E path |
| Auth, authorization, privacy, or security | Existing policy, negative paths, trust boundaries, recovery guidance |
| Schema, data, migration, or deletion | Storage contract, migration history, rollback/recovery, integration proof |
| External provider or async behavior | Provider contract, adapters, failure modes, job or integration proof |
| Architecture or shared abstraction | Architecture document, applicable decisions, dependency checks |
| Deployment or runtime | Environment, rollout, rollback, observability, operational proof |
| Complex or multi-session work | One active task plan and directly relevant child state |
| Existing project map | Relevant workspace, boundary, convention, and validation sections; verify affected claims against current evidence |
| Missing or stale project map | `project-overview` when orientation would materially improve routing |

## Context Budget

Keep the mandatory entry context to `AGENTS.md` plus `WORKFLOW.md`. The project
map is conditional repository context, not mandatory for unrelated requests.
Do not load all stack skills, references, completed tasks, or generated evidence
by default.

## Authority Boundary

Retrieval does not grant mutation authority. Finding a defect during review or
diagnosis does not authorize fixing it. Historical task artifacts and generic
skill references do not override current product behavior, repository
conventions, or explicit human direction. A project map accelerates discovery
but never overrides contradictory current repository evidence.
