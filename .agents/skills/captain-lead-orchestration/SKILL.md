---
name: captain-lead-orchestration
description: Dispatch an authorized durable Harness task to a dedicated Codex task lead through the current Herdr workspace, supervise its execution and validation, and retain review and closeout authority in the calling agent. Use when the human explicitly invokes this skill with a task identifier such as TSK-001 and wants that existing `.harness/tasks/` task executed by the configured Terra High lead.
---

# Captain Lead Orchestration

Act as the supervising architect. Delegate one existing Harness task to one
dedicated task lead, verify its evidence, and keep the Harness state machine
authoritative. Herdr transports prompts and agent state; it does not replace
Harness task artifacts or completion gates.

## Load The Task And Contracts

1. Read the applicable `AGENTS.md`, `.harness/docs/WORKFLOW.md`,
   `.harness/reviewers.json`, and the active task under `.harness/tasks/`.
   Resolve a short identifier such as `01` only when it maps to exactly one
   task directory. Return `blocked` on a missing or ambiguous identifier.
2. Require an accepted observable outcome, scope, non-goals, boundary, proof
   path, and implementation authority. Do not invent missing product intent or
   execute a task with an unresolved human-judgment gate.
3. Classify the task from current evidence. Load only the Harness documents and
   repository skills triggered by its boundary, stack, risks, validation, and
   current state. Require `engineering-execution` for implementation and
   `code-review` for the later review gate.
4. For durable or decomposed work, require the active plan to be current. A
   child task must have one observable outcome, primary boundary and owner,
   dependencies, rollback boundary, acceptance criteria, and independent proof.
5. Select `profiles.captain-lead-orchestration`. Require exactly one enabled
   task lead using `workspace: current-repository`, provider `codex`, model
   `gpt-5.6-terra`, effort `high`, `dispatch: single`, supervisor
   `current-agent`, and a fresh lead across task identifiers. Reject invalid
   configuration before changing any Herdr pane.
6. In direct mode, use the current repository root. When an authorized
   `captain-fleet-orchestration` brief assigns an isolated worktree, validate it
   with Git worktree evidence, require the same Git common directory and exact
   child identity, then treat that worktree as the current repository for this
   task only.

## Establish The Supervision Boundary

- Keep the current agent responsible for intake, decomposition, human gates,
  scope, review synthesis, acceptance, and closeout.
- Give the task lead responsibility for only the authorized task's analyze,
  plan, execute, and validate states. The lead must keep the durable task plan
  and validation evidence current as work progresses.
- Do not let the task lead create or dispatch another lead. When new evidence
  requires decomposition, architecture change, scope expansion, destructive
  action, or weaker proof, require it to stop and report the decision to the
  supervisor.
- Permit reuse of the same lead for correction loops on the same task. Never
  reuse that lead for another task, and never create two logical leads for the
  same active task.
- Allow at most one single mutating task lead in each assigned Git working tree.
  Block or wait at a safe boundary when another task lead or a frozen review is
  active. Do not make local implementation edits while the lead is working.

## Resolve The Current Herdr Workspace

1. Apply the configured current-context and fallback-session policy. When the
   environment flag equals `1`, require `HERDR_WORKSPACE_ID`, `HERDR_TAB_ID`,
   and `HERDR_PANE_ID`; use the current context and do not pass `--session`.
2. When caller context is absent, perform only the configured create-or-attach
   fallback, then stop and ask the human to resume inside the managed pane.
   Return `blocked` when session identity is ambiguous; never select the first
   listed session or stop unrelated session state.
3. Verify the installed Herdr protocol and provider flags before starting an
   agent. Do not substitute another model, effort, provider, sandbox, or
   approval policy when configuration is unavailable.
4. Inspect the current layout and live agents. Create a sibling pane right or
   down with the repository working directory and no focus. Use the returned
   pane identifier rather than inferring it from layout order.
5. Generate the configured logical name from a normalized task identifier and
   stable repository-path hash. Reject collisions belonging to another task.
   Start Codex with the configured `gpt-5.6-terra`, effort `high`,
   `workspace-write` sandbox, and `approval_policy: never` translated to native
   provider arguments after the Herdr `--` separator.

### Windows PowerShell Runtime

Support Windows PowerShell 5.1 and PowerShell 7 without requiring Bash or WSL.
In a PowerShell caller pane:

- resolve `herdr`, `codex`, and `git` with `Get-Command` and reject missing
  dependencies before changing panes;
- read injected Herdr identity from `$env:HERDR_WORKSPACE_ID`,
  `$env:HERDR_TAB_ID`, and `$env:HERDR_PANE_ID`;
- use resolved absolute paths, `Join-Path`, and PowerShell argument arrays or
  the call operator so spaces and Windows separators remain one argument; and
- avoid POSIX exports, command substitution, process substitution, `/tmp`,
  executable-bit assumptions, and `&&`/`||` control flow.

Pass provider-native arguments after Herdr's literal `--` separator in both
shell families. A PowerShell lead remains a native PowerShell workflow even
when Git for Windows uses its own internal helpers. Return `blocked` rather
than silently relaunching the task through Git Bash or WSL.

## Build And Dispatch The Lead Brief

Read `.harness/templates/task-lead-brief.md` and fill every field in working
context. Include:

- task, request, and correlation identifiers;
- explicit repository root and current Herdr workspace identity;
- parent task, wave, assigned worktree, and verified baseline when fleet-managed;
- accepted outcome, scope, non-goals, boundaries, and dependencies;
- current Harness state and active task artifact paths;
- selected skills and compiled applicable rules;
- expected file responsibilities and stop conditions;
- exact validation expectations and closeout exclusions;
- pre-existing worktree changes that must be preserved.

Send one complete brief with `agent prompt --wait` and the configured timeout.
Treat prompt delivery, agent settlement, implementation completion, and proof
completion as separate facts. On timeout or stalled transport, inspect agent
state and recent terminal output before at most one deliberate transport
recovery; never resend blindly.

## Supervise Harness Execution

1. Require progress to follow the active Harness states. Inspect task artifacts,
   the worktree, and validation output at meaningful state transitions instead
   of accepting the lead's summary as evidence.
2. Capture human corrections through the Harness correction loop. Update the
   accepted outcome, scope, plan, and proof before asking the lead to resume;
   invalidate and rerun affected validation or review.
3. Accept only a completion report matching the task ID, request ID,
   correlation token, repository root, and logical lead identity. Require the
   report to name changed surfaces, exact checks and results, skipped proof,
   blockers, residual risk, and proposed next Harness state.
4. Verify the final diff stays within scope, durable artifacts are current, and
   behavior-appropriate proof passed. A failed or missing required check
   returns to the same task lead for correction and revalidation.
5. After implementation activity stops, invoke the base `code-review` gate on
   the actual diff and proof. Invoke external review only when the human has
   separately authorized its workflow. A hard finding returns to the same lead
   with the finding contract, then to validation and a fresh review.
6. Close only when review is `approved`, required human acceptance is resolved,
   the observable outcome exists, and all child and integration proof is
   complete. The task lead cannot close the parent or approve its own work.

## Return The Orchestration Report

Return:

```text
Task:
Task Lead:
Herdr Context:
Harness State:
Outcome:
Changed Surfaces:
Validation:
Review Result:
Human Decisions:
Residual Risk:
Next State:
```

Return `blocked` with the concrete missing authority, evidence, configuration,
or recoverable transport condition when safe progress cannot continue.
