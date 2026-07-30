# Task Lead Brief

## Identity

- Task ID: `{{task_id}}`
- Request ID: `{{request_id}}`
- Correlation token: `{{correlation_token}}`
- Logical lead: `{{logical_lead_name}}`
- Repository root: `{{repository_root}}`
- Herdr workspace: `{{herdr_workspace_id}}`
- Herdr tab: `{{herdr_tab_id}}`
- Supervisor: `current-agent`
- Execution mode: `{{direct_or_fleet}}`
- Parent task: `{{parent_task_id_or_none}}`
- Fleet wave: `{{fleet_wave_or_none}}`
- Assigned Git worktree: `{{assigned_worktree_or_current_repository}}`
- Verified baseline: `{{verified_baseline}}`

## Harness Assignment

- Current state: `{{current_harness_state}}`
- Observable outcome: `{{observable_outcome}}`
- Scope: `{{scope}}`
- Non-goals: `{{non_goals}}`
- Primary boundary: `{{primary_boundary}}`
- Supporting boundaries: `{{supporting_boundaries_or_none}}`
- Dependencies and rollback boundary: `{{dependencies_and_rollback}}`
- Active task artifacts: `{{active_task_artifact_paths}}`

## Execution Contract

- Selected core skill: `{{selected_core_skill}}`
- Selected primary skill: `{{selected_primary_skill_or_none}}`
- Supporting skill: `{{supporting_skill_or_none}}`
- Applicable MUST rules: `{{applicable_must_rules}}`
- Applicable SHOULD rules: `{{applicable_should_rules}}`
- Repository convention overrides: `{{repository_convention_overrides_or_none}}`
- Expected files and responsibilities: `{{expected_files_and_responsibilities}}`
- Pre-existing changes to preserve: `{{preexisting_changes_or_none}}`
- Stop conditions: `{{stop_conditions}}`

## Proof

- Required validation: `{{required_validation}}`
- Acceptance criteria: `{{acceptance_criteria}}`
- Integration proof: `{{integration_proof_or_none}}`

## Authority

Analyze, plan, implement, and validate only this accepted task. Keep its durable
Harness artifacts current. Do not create another lead, expand scope, change the
accepted architecture direction, weaken proof, perform an unapproved
difficult-to-recover action, approve your own work, or close the parent task.
Stop and report any required human decision to the supervisor.

## Required Completion Report

Return the task ID, request ID, correlation token, repository root, logical lead
identity, final Harness state, outcome, changed surfaces, exact checks and
results, skipped proof, blockers, residual risk, and proposed next state.
