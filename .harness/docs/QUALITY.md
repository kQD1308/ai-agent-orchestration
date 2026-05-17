# Quality

Use this document during the `review` step of the workflow.

The review should check whether the change is correct, scoped, and credibly
validated for the type of task that was performed.

## Core Review Checks

- The change addresses the confirmed task framing directly.
- The scope stayed within the confirmed boundary.
- Naming, structure, and behavior match repository conventions.
- Validation evidence matches the changed surface.
- Remaining risk is explicit when proof is partial.

## Review By Task Type

### Feature

Check that:

- The included behavior works as framed
- The excluded behavior stayed out of scope
- Boundary ownership is still clear
- User-visible states are coherent

### Bugfix

Check that:

- The original failure mode is actually addressed
- The fix is close to the root cause
- Nearby behavior did not regress
- The fix did not quietly expand into redesign

### Refactor

Check that:

- Behavior remained stable unless a change was explicitly confirmed
- Responsibility boundaries are clearer after the change
- Cleanup did not widen into unrelated edits

### Infra-Ops

Check that:

- The target environment is explicit
- Rollout and rollback expectations are clear
- Local proof is not overstated as production proof

## Scope Discipline

Review should fail if:

- The agent changed unrelated files without clear need
- The task expanded beyond confirmed framing without approval
- A supporting boundary took over the work from the primary boundary without reason
- The change introduced a shared abstraction without sufficient justification

## Review Output Contract

At the end of review, the agent should be able to say:

```text
Review Result: Acceptable
Scope: Stayed within backend user listing and permission boundary
Validation Match: Focused proof is appropriate for the changed API path
Residual Risk: pagination edge cases and production-scale data volume remain unverified
Follow-Up: consider adding integration proof for permission variants
```
