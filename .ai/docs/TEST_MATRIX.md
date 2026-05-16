# Test Matrix

This file maps change surface to proof.

The goal is not to run every possible check. The goal is to choose the
smallest validation set that gives credible evidence for the task.

## Proof Levels

| Level | Meaning |
| --- | --- |
| Quick | Narrow validation close to the changed surface |
| Focused | Stronger proof for behavior, integration, or shared contracts |
| Operational | Proof tied to runtime, deploy, environment, or release path |

## Proof By Task Type

### Feature

Expected proof may include:

- Build or lint proof for the changed stack
- Behavior proof for the new capability
- Manual verification of included and excluded scope
- Integration or API proof when the feature crosses boundaries

### Bugfix

Expected proof may include:

- Reproduction note for the original issue
- Proof that the corrected path now behaves as expected
- Regression check for nearby behavior

### Refactor

Expected proof may include:

- Existing tests or narrow checks proving behavior stayed stable
- Contract-level proof for the unchanged surface
- Manual note when automated proof is unavailable

### Infra-Ops

Expected proof may include:

- Config lint or syntax validation
- Dry-run or workflow validation
- Environment-specific proof when the change touches runtime or deploy paths
- Rollback note when the blast radius is meaningful

## Proof By Change Surface

| Change Surface | Typical Proof |
| --- | --- |
| Docs-only | Proofread changed content |
| Single-file logic change | Nearest unit or project test |
| Shared business rule | Unit plus focused regression proof |
| UI flow | Lint, build, and manual UI verification |
| API contract | Unit, integration, or request-level proof |
| Data or persistence | Integration or data-shape proof |
| CI or workflow | Lint, dry-run, or workflow validation |
| Deploy or runtime config | Operational proof and rollback note |

## Selection Rules

- Start with the proof closest to the primary boundary.
- Add stronger proof when the task touches shared contracts, multiple layers, or high-risk paths.
- Do not escalate to heavier proof by habit alone.
- Do not stop at quick proof when the task changes public behavior, auth, data, or deploy paths.

## Evidence Standard

For every task, record:

- What command or check was run
- Whether it passed or failed
- What the proof actually covers
- What was skipped and why
- What risk remains unproven

## Output Expectation

At the end of validation, the agent should be able to say:

```text
Proof Level: Focused
Primary Boundary: Backend API handler
Checks Run: pytest tests/api/test_users.py, manual request check
Coverage: user listing response and permission gate
Skipped: full E2E, because frontend was unchanged
Residual Risk: pagination behavior was not exercised at production scale
```
