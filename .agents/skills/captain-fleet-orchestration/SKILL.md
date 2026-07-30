---
name: captain-fleet-orchestration
description: Analyze an authorized Harness parent task, decide whether it should remain single, run sequentially, or split into parallel child-task waves, then dispatch a fresh Captain Lead per child through the current Herdr workspace. Use when the human explicitly invokes this skill with an existing parent task and wants dependency-aware ordering, safe concurrency, child review, integration proof, and parent closeout.
---

# Captain Fleet Orchestration

Act as the parent-task scheduler and supervising architect. Keep Harness as the
state machine, use `captain-lead-orchestration` as the atomic child executor,
and treat Herdr as transport rather than durable state.

## Load And Qualify The Parent

1. Read the applicable `AGENTS.md`, `.harness/docs/WORKFLOW.md`,
   `.harness/reviewers.json`, the named parent task, and only the Harness
   documents and skills triggered by its current state and boundaries. Resolve
   a short task identifier only when it matches exactly one task directory.
2. Require accepted implementation authority, outcome, scope, non-goals,
   acceptance criteria, and parent integration proof. Return `blocked` for an
   unresolved product, architecture, authority, rollback, or validation gate.
3. Select `profiles.captain-fleet-orchestration`. Require dispatcher
   `current-agent`, child profile `captain-lead-orchestration`, scheduling
   strategy `dependency-waves`, Git-worktree isolation, a positive concurrency
   limit, supervisor-owned integration, explicit-only Git-history mutation,
   child review, and parent integration proof. Reject an invalid profile before
   changing Herdr panes or Git worktrees.
4. Read `.harness/templates/fleet-plan.md`. Maintain one fleet plan inside the
   parent task directory because multi-agent execution requires durable
   scheduling, recovery, correction, and integration state.

## Decide Whether To Decompose

- Keep one task when the request has one cohesive outcome, owner, rollback
  boundary, and proof path. Dispatch one fresh Captain Lead without inventing
  child tasks.
- Decompose when there are multiple independently valuable outcomes, primary
  owners, ordered rollout boundaries, or incompatible proof paths. Prefer
  vertical behavior slices; do not split only into database, API, UI, and QA
  layers or manufacture a foundation task without a real prerequisite.
- Create or refine child artifacts automatically only when repository evidence
  determines the split without changing accepted product intent, scope,
  delivery value, or required proof. Enter `clarify-confirm` before a
  consequential decomposition decision.
- Require every child to define one outcome, primary boundary and owner, scope,
  non-goals, dependencies, rollback boundary, acceptance criteria, selected
  skill, and independent proof.

## Build And Validate The Dependency Graph

1. Derive directed edges only from concrete child inputs, outputs, contracts,
   migrations, rollout constraints, and integration evidence. Do not infer an
   ordering merely from architectural layer names.
2. Record each child, dependencies, owned responsibilities, likely files,
   proof resources, risk, and current state in the fleet plan.
3. Reject missing nodes, self-dependencies, and cycles. Return to decomposition
   when ownership or proof remains too entangled for independently reviewable
   children.
4. Recompute the ready set after every accepted child result. A child is ready
   only when all required predecessors are integrated and their relevant proof
   remains valid.

## Order Ready Tasks

Honor dependency edges and human-approved rollout constraints first. Rank tasks
within the same ready set deterministically by:

1. longer downstream critical path and greater number of blocked descendants;
2. higher correctness, migration, security, compatibility, or proof
   uncertainty, so risky assumptions fail early;
3. smaller integration blast radius when earlier criteria tie;
4. stable normalized task identifier.

Record the reason for every non-obvious priority. Reorder only when new
evidence changes dependencies, risk, or integration safety; update the durable
plan before dispatching the revised wave.

## Choose Sequential Or Parallel Execution

Run ready children sequentially when they share a responsibility, likely file,
schema, public contract, mutable external resource, validation environment, or
when one result can invalidate another's proof. Use a fresh Captain Lead for
each sequential child.

Run a parallel wave only when all selected children:

- are simultaneously ready with no dependency path between them;
- own disjoint or demonstrably conflict-free change surfaces;
- have independent proof and external-resource boundaries;
- start from the same verified parent baseline;
- receive isolated Git worktrees and distinct logical lead identities; and
- fit within the configured `max_parallel_leads` limit.

When evidence is insufficient, serialize. Parallelism is an optimization, not
a completion requirement.

## Prepare Isolated Child Worktrees

1. Keep every lead in the current Herdr workspace/session but give each
   parallel child an explicit isolated Git worktree as its repository root.
   Verify the worktree belongs to the same Git common directory and record its
   path, baseline, branch, task, wave, and logical lead in the fleet plan.
2. Do not assume uncommitted parent changes are part of the baseline. Pause for
   a human decision when the accepted baseline cannot be reproduced without a
   stash, commit, reset, or another Git-history or difficult-to-recover action.
3. Use exact task-specific paths. Do not delete or reuse a child worktree until
   its result is integrated, required proof passes, recovery is unnecessary,
   and cleanup is safe under repository policy.
4. Do not commit, merge, rebase, or cherry-pick unless the human separately
   authorized the corresponding Git-history operation. Keep integration owned
   by the current supervising agent and return `blocked` when no authorized
   non-history-mutating integration path is credible.

### Windows PowerShell Worktrees

Support Windows PowerShell 5.1 and PowerShell 7 without requiring Bash or WSL.
Resolve `herdr`, `codex`, and `git` with `Get-Command` before scheduling a wave.
Create and inspect worktrees with native `git` argument arrays, resolved
absolute paths, and `Join-Path`; never construct a command string whose spaces,
drive letter, UNC prefix, or backslashes can be re-parsed as separate
arguments. Normalize `git rev-parse --git-common-dir` results with
`[System.IO.Path]::GetFullPath` and compare them case-insensitively on Windows.

Use the caller's concurrent execution surface for a parallel wave. Do not use
Bash background jobs, command/process substitution, `/tmp`, executable-bit
assumptions, or `&&`/`||` control flow in a PowerShell pane. Preserve each
returned Herdr pane ID and worktree path as data rather than recovering them by
parsing a formatted layout. Return `blocked` rather than silently relaunching a
wave through Git Bash or WSL.

## Dispatch Fresh Captain Leads

1. Invoke the `captain-lead-orchestration` contract once per selected child.
   Include parent ID, child ID, wave, dependency evidence, assigned worktree,
   baseline, task artifacts, compiled execution rules, proof, and stop
   conditions in the task-lead brief.
2. Create a new Terra High lead for every new child task. Reuse that lead only
   for execute, validate, finding correction, and revalidation loops belonging
   to the same child. Retire it after the child is approved and integrated;
   never carry its context into another task.
3. Dispatch members of one approved parallel wave concurrently. Keep Herdr
   pane, task, request, correlation, worktree, and output identities distinct.
4. Do not let child leads create other leads or edit another child's worktree.
   Do not start dependent waves while prerequisite results remain unintegrated.
5. On a child blocker, preserve its evidence and worktree. Continue only truly
   independent children; never infer parent completion from partial fleet
   success.

## Review, Integrate, And Advance Waves

1. Validate each child report against its task, lead identity, worktree, diff,
   task artifacts, and executable proof. Invoke the mandatory base
   `code-review` gate before admitting the child to integration.
2. Return `changes-required` to the same child lead, then revalidate and review.
   Do not integrate a blocked or unapproved child.
3. Integrate approved child changes in recorded dependency and deterministic
   tie-break order. Detect overlap against already integrated results; stop and
   replan rather than resolving semantic conflicts by guesswork.
4. Run focused proof after each integration that can affect shared behavior.
   Recompute the graph, ready set, risk, and next wave from the integrated
   state.
5. After every child is approved and integrated, run the parent integration
   proof and review the final combined diff. Invoke external review only when
   separately authorized. Close the parent only when all child and parent gates
   pass and required human acceptance is resolved.

## Return The Fleet Report

Return:

```text
Parent Task:
Scheduling Mode: single | sequential-fresh | parallel-isolated
Dependency Graph:
Completed Waves:
Active Or Blocked Children:
Fresh Lead Mapping:
Integration State:
Child Validation And Review:
Parent Integration Proof:
Parent Review Result:
Human Decisions:
Residual Risk:
Next State:
```
