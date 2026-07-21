---
name: code-review
description: Review a final diff or implementation for behavioral correctness, regressions, scope, architecture, maintainability, selected-skill compliance, and validation quality. Use for explicit code-review requests and as the mandatory review gate after implementation and validation, returning changes-required when a hard contract is violated.
---

# Code Review

Read `../../docs/QUALITY.md`. Inspect the accepted outcome, final diff,
execution contract, selected stack skills, and actual validation output.

## Review Order

1. Find correctness, security, data, and regression failures.
2. Check scope and unintended behavior changes.
3. Check module ownership, dependencies, coupling, duplication, abstraction,
   error paths, and testability.
4. Verify applicable `MUST` and `SHOULD` skill rules.
5. Verify that proof exercises the behavior claimed complete.

## Findings

Lead with findings ordered by severity and cite the affected file or behavior.
For each hard finding, state the violated contract, evidence, required change,
and revalidation. Do not hide a hard failure under optional follow-up advice.

## Result

Return exactly one review state:

- `approved` when no hard finding remains.
- `changes-required` when implementation can correct a hard finding.
- `blocked` when authority or required proof is unavailable.

After changes, inspect the updated diff and validation again before approval.
