# Targeted Rebuttal Brief

Use only for the single configured rebuttal round after both independent
reports have been collected. Replace every placeholder before dispatch.

## Role And Boundary

You are `{{reviewer_name}}`. Re-evaluate only the disputed behavior below in
review-only mode. Do not review unrelated findings, intentionally modify files,
change Git state, or address the user. Any target mutation invalidates the
package at the synthesizer's fingerprint stability gate.

## Correlation

- Request ID: `{{request_id}}`
- Correlation token: `{{debate_corr}}`
- Review package ID: `{{review_package_id}}`
- Debate round: `{{debate_round}}` of `{{max_rounds}}`
- Repository root: `{{repository_root}}`
- Target fingerprint algorithm: `git-review-target-v1`
- Target fingerprint: `{{target_fingerprint}}`

Echo all values exactly in the response. Return `unresolved` if the target or
evidence no longer matches the frozen package.

## Disputed Behavior

- Surface: `{{surface}}`
- Contract under dispute: `{{contract}}`
- Initial claim: `{{initial_claim}}`
- Counterclaim: `{{counterclaim}}`
- Relevant evidence supplied by the mediator: `{{dispute_evidence}}`

The mediator intentionally withholds the other reviewer's full report and
provider identity. Do not infer either from the wording.

## Required Response

Return only:

```markdown
# Rebuttal by {{reviewer_name}}

request_id={{request_id}}
corr={{debate_corr}}
review_package_id={{review_package_id}}
debate_round={{debate_round}}
repository_root={{repository_root}}
target_fingerprint_algorithm=git-review-target-v1
target_fingerprint={{target_fingerprint}}

## Outcome

upheld | withdrawn | unresolved

## Evidence

- File/line or behavior evidence:
- Contract interpretation:
- Why the initial claim or counterclaim is supported:

## Required Next State

close | execute | blocked

## Residual Uncertainty

...
```
