# Fleet Execution Plan

## Parent Contract

- Parent task: `{{parent_task_id}}`
- Observable outcome: `{{observable_outcome}}`
- Scope: `{{scope}}`
- Non-goals: `{{non_goals}}`
- Acceptance criteria: `{{acceptance_criteria}}`
- Integration proof: `{{parent_integration_proof}}`
- Current Harness state: `{{current_harness_state}}`

## Scheduling Decision

- Mode: `{{single_or_sequential_fresh_or_parallel_isolated}}`
- Reason: `{{scheduling_reason}}`
- Verified baseline: `{{verified_parent_baseline}}`
- Maximum parallel leads: `{{max_parallel_leads}}`
- Integration method and authority: `{{integration_method_and_authority}}`
- Stop conditions: `{{stop_conditions}}`

## Dependency Graph

| Child | Outcome | Dependencies | Boundary And Owner | Likely Files | Proof | Risk | State |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `{{child_id}}` | {{child_outcome}} | {{dependencies_or_none}} | {{boundary_and_owner}} | {{likely_files}} | {{proof}} | {{risk}} | {{state}} |

## Wave Plan

| Wave | Child | Priority Reason | Worktree | Baseline | Logical Lead | Status |
| --- | --- | --- | --- | --- | --- | --- |
| {{wave}} | `{{child_id}}` | {{priority_reason}} | {{worktree_or_current}} | {{baseline}} | {{logical_lead}} | {{status}} |

## Integration Queue

| Order | Child | Child Review | Integration Result | Focused Proof | Residual Conflict |
| --- | --- | --- | --- | --- | --- |
| {{order}} | `{{child_id}}` | {{review_result}} | {{integration_result}} | {{focused_proof}} | {{residual_conflict_or_none}} |

## Human Feedback And Corrections

| Date | Directive | Outcome, Scope, Or Proof Impact | Superseded Decision | Resolution |
| --- | --- | --- | --- | --- |

## Recovery And Closeout

- Active or preserved worktrees: `{{active_or_preserved_worktrees}}`
- Blocked children and recovery: `{{blocked_children_and_recovery}}`
- Parent integration validation: `{{parent_integration_validation}}`
- Parent review result: `{{parent_review_result}}`
- Residual risk: `{{residual_risk}}`
- Next Harness state: `{{next_harness_state}}`
