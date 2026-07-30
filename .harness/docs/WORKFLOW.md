# Workflow

This is the canonical adaptive workflow. The objective is reliable engineering
execution with the least process that can preserve scope, quality, and proof.

## Route The Request

| Request shape | Default path |
| --- | --- |
| Read-only answer, review, diagnosis, plan, or status | Inspect the smallest authoritative surface, answer with evidence, do not mutate |
| Bounded change | Use an ephemeral plan, implement, validate, review, and report |
| Durable or decomposed change | Maintain one task plan, execute verified slices, then run integration proof |
| Consequential ambiguity | Inspect enough to present the decision, pause before mutation |

## Decide Independently

Do not let one risk label decide every process choice. Answer these questions
independently during intake:

1. Does the request contain multiple independently valuable outcomes that must
   be decomposed?
2. Does the work need durable memory across sessions, agents, dependencies, or
   recovery steps?
3. Does a product, architecture, authority, or irreversible-risk decision need
   human judgment?
4. What executable or observable proof matches the affected behavior?

## Orient In The Repository

For repository work, use `.harness/project-map.md` when it exists to locate the
likely workspace, boundary, and proof commands. It is a compact navigation aid,
not authority over current manifests, configuration, code, tests, or CI. Verify
claims that affect the task. Use `project-overview` when the map is missing or
materially stale and orientation would improve routing.

## State Contracts

| State | Required input | Required output | Exit condition | Return or stop condition |
| --- | --- | --- | --- | --- |
| `intake` | Raw request | Observable outcome, constraints, request mode | Outcome can be restated without inventing intent | Stay read-only and ask when intent is consequentially ambiguous |
| `classify` | Intake, project map when relevant | Task type, affected surface, work shape, risk flags | Routing decisions are explicit | Inspect more evidence when stack or boundary is unknown |
| `decompose` | Oversized outcome | Parent goal, child outcomes, dependencies, integration proof | Every child is independently reviewable and verifiable | Return to intake when slices still hide product decisions |
| `clarify-confirm` | Unknowns or judgment trigger | Accepted scope, non-goals, decision record when lasting | Human-owned choices are authoritative | Block mutation while a required decision is open |
| `analyze` | Confirmed outcome | Execution path, change map, boundary ownership, proof path | The smallest credible change surface is known | Continue analysis or return to clarify when direction changes |
| `select-skill` | Boundary and stack evidence | Stack Profile, primary skill, applicable rules | Skill confidence is sufficient or generic fallback is selected | Do not guess a framework from generic manifests |
| `plan` | Analysis and applicable rules | Steps, file responsibilities, split decisions, validation plan | Plan can be executed and reviewed in coherent slices | Decompose when the plan still has multiple primary outcomes |
| `execute` | Accepted plan and execution contract | Scoped implementation and tests | Applicable hard rules are satisfied or explicitly unresolved | Return to clarify for scope drift or architecture changes |
| `validate` | Implementation | Commands/checks, results, coverage, gaps | Required proof passes or failure is recorded | Return to execute on failed proof |
| `review` | Final diff, proof, execution contract | Findings and `approved`, `changes-required`, or `blocked` | No unresolved hard finding remains | `changes-required` returns to execute then validate |
| `accept` | Approved technical result | Human acceptance when product judgment requires it | Requested outcome is accepted | Return to clarify or execute when acceptance changes scope |
| `close` | Approved result | Outcome, changed surfaces, proof, limitations, harness delta | Durable state is current and claims match evidence | Do not close with missing required proof or hard findings |

## Decomposition Flow

Decompose before full planning when the request has multiple observable
outcomes, multiple primary owners, meaningful sequencing, separate rollback
boundaries, or no credible single-pass validation path.

```text
parent outcome
  -> scope analysis
  -> child outcomes and dependency graph
  -> human confirmation when delivery choices are consequential
  -> child task flow for each slice
  -> parent integration validation
  -> parent close
```

Prefer vertical behavior slices. Do not defer all tests into a final task or
split only by database, API, UI, and QA when that leaves unprovable intermediate
states.

## Execution And Review Loop

```text
analyze
  -> select skill and applicable rules
  -> plan file responsibilities and proof
  -> execute
  -> validate
  -> review
       approved ---------> close or human acceptance
       changes-required -> execute -> validate -> review
       blocked ----------> report the concrete blocker
```

Review is a gate, not commentary. A hard execution, skill, security, or proof
finding cannot be deferred while marking the task complete.

## Human Feedback And Correction Loop

Explicit human corrections during active work are authoritative inputs, not
informal commentary. Stop the affected work at a safe boundary and capture the
correction before continuing:

```text
execute | validate | review
  -> human correction
  -> capture the directive, impact, and superseded decision
  -> update the accepted outcome, scope, plan, and proof
  -> clarify-confirm when consequential ambiguity remains; otherwise analyze
  -> execute -> validate -> review
```

Keep clarifications that do not change the accepted direction in working
context. Record corrections in the active task plan for durable or decomposed
work, including what they supersede and how they were resolved. If a correction
changes the accepted outcome, scope, execution direction, or proof and no
durable task plan exists, reclassify the work as durable and create one before
resuming. Any validation or review invalidated by the correction must be rerun.

At closeout, classify captured decisions. Keep task-local choices in the task
record. Propose lasting product or architecture choices for promotion into
`.harness/decisions/`, and propose reusable agent or process rules as Harness
contract changes. Promote them only after human confirmation unless the human
already explicitly requested durable recording.

## Artifact Policy

- Read-only requests do not create harness artifacts.
- An adopted `.harness/project-map.md` is a compact consumer-owned orientation
  artifact. Generated discovery caches remain ignored local runtime data.
- Bounded changes keep the plan in working context and use Git, tests, and the
  final report as evidence unless a material human correction requires durable
  capture.
- Durable or decomposed work uses one evolving task directory. Keep parent
  progress, human corrections, task-local decisions, recovery, and validation
  current.
- Promote only lasting product or architecture choices into `.harness/decisions/`.
- Generated logs, caches, session state, and reproducible test output are local
  runtime data, not repository truth.
- When a change invalidates the project map, report the harness delta and update
  it only when the accepted scope includes that documentation change.

## Completion Standard

A task is complete only when the observable outcome exists, the final diff
matches the accepted scope, behavior-appropriate proof has passed or its exact
gap is disclosed, review is approved, and residual risk is explicit. Parent
work also requires every child task and the integration proof to be complete.
