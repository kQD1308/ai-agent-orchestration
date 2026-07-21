# Quality Review

Review is an acceptance gate after validation. Inspect the final diff, proof,
execution contract, and selected skills; do not rely only on the implementer's
summary.

## Outcomes

- `approved`: no unresolved hard finding; evidence supports the completion claim.
- `changes-required`: one or more correctable hard findings return to execute.
- `blocked`: required proof or authority is unavailable and work cannot safely continue.

`Needs follow-up` is not an approval state for a failed hard rule.

## Review Dimensions

### Outcome And Scope

- The diff directly produces the accepted observable outcome.
- Non-goals stayed out of scope and unrelated files were not changed.
- Newly discovered work did not enter the task without approval.

### Correctness And Failure Behavior

- Main, boundary, error, empty, permission, and relevant concurrency paths are correct.
- Bug fixes address the root cause and include regression proof.
- Refactors preserve the declared contract.

### Architecture And Maintainability

- File and module responsibilities match the plan or have a documented reason to differ.
- Dependency direction and boundary parsing remain coherent.
- No avoidable duplication, cyclic ownership, speculative abstraction, or hidden coupling was added.
- Changed code remains understandable, testable, and aligned with repository conventions.
- Large or complex files were split when responsibility evidence required it;
  arbitrary extraction was avoided.

### Skill Compliance

- Every applicable `MUST` rule has direct diff or proof evidence.
- Exceptions to `SHOULD` rules record evidence, reason, and impact.
- Generic skill preferences did not override repository-local conventions.

### Validation Match

- Proof exercises the changed behavior at the nearest credible boundary.
- Public, data, security, cross-layer, and operational behavior has stronger proof where required.
- Commands, results, skipped checks, and residual gaps are reported accurately.

## Finding Contract

Each hard finding includes severity, affected file or behavior, violated
contract, evidence, required correction, and required revalidation.

```text
Severity:
Surface:
Contract:
Evidence:
Required Change:
Revalidation:
```

## Skill Compliance Table

```text
| Applicable Rule | Strength | Result | Evidence Or Exception |
| --- | --- | --- | --- |
```

## Return Loop

`changes-required` returns to execution. Run the nearest failed or affected
proof, then all required validation, then review the updated final diff again.
Do not close from the execute or validate state.

## Review Output

```text
Review Result: approved | changes-required | blocked
Outcome And Scope:
Correctness:
Architecture And Maintainability:
Skill Compliance:
Validation Match:
Residual Risk:
Next State:
```
