# Cross-Review Synthesis Contract

Use this contract only after collecting every report required by the selected
profile.

## Admission Gate

Admit a report only when its explicit repository root,
`git-review-target-v1` algorithm, target fingerprint, request ID, review package
ID, reviewer identity, and reviewer-specific correlation token match the frozen
package. Validate every field during collection; do not infer a missing value
from pane state or prose. Treat a missing or mismatched required report as
`blocked`.

## Target Stability Gate

Rerun the exact frozen fingerprint command after initial report collection,
after any rebuttal collection, and immediately before the final verdict. A
mismatch abandons the package and returns `blocked`; matching report text never
overrides a changed working tree.

## Reconcile Findings

1. Normalize each finding into severity, surface, violated contract, evidence,
   impact, required change, and revalidation.
2. Deduplicate reports that identify the same root cause. Preserve attribution
   as `GPT`, `Gemini`, or `Both`; agreement increases attention, not truth.
3. Inspect the target and applicable contract for every proposed hard finding.
   Reject unsupported preferences and speculative refactors.
4. Keep distinct root causes separate even when they affect the same file.
5. Separate optional improvements from hard findings before deciding a verdict.

## Debate Gate

- Keep the initial reports independent and admissible before opening debate.
- Open only the configured targeted-rebuttal round for a material disagreement.
- Require configured `max_rounds` to equal `1`; reject a profile that permits
  more than one round.
- Keep the same target fingerprint and package ID, but use a fresh correlation
  token for every rebuttal report.
- Send only the disputed claim, counterclaim, and relevant evidence. Never send
  full reports or allow direct reviewer-to-reviewer conversation.
- Do not debate a finding that already has independently verified hard evidence;
  record `changes-required` instead.
- Treat a missing, mismatched, timed-out, or unresolved rebuttal as unresolved;
  never start a second round.

## Resolve Disagreement

- Do not vote or average verdicts.
- When one reviewer supplies a supported hard finding, require correction even
  if the other reviewer approved.
- When reviewers contradict each other, use the bounded rebuttal round when
  configured, then inspect the narrow behavior and run a safe focused check
  when feasible.
- When authority or essential evidence cannot resolve the contradiction, return
  `blocked` and state what evidence or decision is required.
- Record why a reported finding was accepted, merged, downgraded to optional,
  or rejected.

## Decide The Final State

- `approved`: all required reports match, no verified hard finding remains,
  and validation supports the completion claim.
- `changes-required`: at least one verified, correctable hard finding remains.
- `blocked`: a required report, stable target, authority, or essential proof is
  unavailable.

Two approvals never override missing required proof. One valid hard finding is
enough to prevent approval.

## Output Additions

Use the repository's base review format and add:

- Coverage contributed by each reviewer.
- Deduplicated findings with attribution.
- Material disagreements, rebuttal outcomes, and their resolution evidence.
- Missing reports or evidence.
- Residual risk and the required next state.
