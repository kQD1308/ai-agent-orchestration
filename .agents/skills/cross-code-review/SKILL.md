---
name: cross-code-review
description: Run independent GPT and Gemini code reviewers in parallel through Herdr, then reconcile their findings by repository evidence rather than voting. Use when the human explicitly requests cross-model review or when validated implementation has material security, data, concurrency, compatibility, infrastructure, cross-stack, or proof risk that benefits from two independent model families.
---

# Cross Code Review

Use two blind reviewers to widen coverage while keeping the current agent
responsible for target integrity, evidence verification, and the final review
state.

## Load The Shared Contract

1. Read the applicable `AGENTS.md` files, `.harness/reviewers.json`,
   `.harness/templates/reviewer-brief.md`, `.harness/docs/QUALITY.md`, the base
   `code-review` skill, and the local
   [`antigravity-code-review`](../antigravity-code-review/SKILL.md) skill.
2. Read [`references/synthesis-contract.md`](references/synthesis-contract.md)
   before dispatch.
3. Select `profiles.cross-code-review`. Require at least two enabled reviewers
   with distinct configured providers. Honor `require_all`; never silently
   downgrade cross-review to a single report. When debate is enabled, require
   `max_rounds` to equal `1`. Before resolving a session or mutating panes,
   require `dispatch: parallel`, `synthesizer: current-agent`, `require_all:
   true`, unique logical reviewer names, `workspace: current-repository`, and
   only the supported `agy` and `codex` provider adapters. Reject invalid
   configuration as `blocked`. Require auto-approved Agy reviewers to configure
   `target_mutation_policy: detect-and-block`.

## Build One Blind Review Package

Freeze one target exactly as required by the Antigravity review skill. Give
both reviewers the same requirement, scope, contracts, validation evidence,
changed files, target fingerprint, request ID, and review package ID. Generate
a distinct correlation token and reviewer name for each. Do not show either
reviewer the other's prompt response, findings, or expected verdict.

Stop implementation activity until both reports are collected or the review
is explicitly abandoned and restarted against a new fingerprint.

## Select The Native Shell Path

Keep orchestration native to the caller pane. In Windows PowerShell 5.1 or
PowerShell 7, use the PowerShell fingerprint command required by the
Antigravity skill and invoke Herdr, Agy, Codex, and Git with PowerShell argument
boundaries. Read injected context through `$env:HERDR_*`; do not require Bash,
WSL, POSIX executable bits, `/tmp`, command substitution, process substitution,
or POSIX control operators. In a POSIX pane, use the Bash helper and existing
POSIX conventions.

Freeze and rerun the same shell-native command for every stability gate. A
review package created with the PowerShell helper must keep that exact
PowerShell command through collection, rebuttal, and synthesis. Return
`blocked` when the helper or a configured provider is unavailable in the
current shell instead of silently crossing into another shell.

## Resolve Session And Reviewer Panes

Apply the current-context and fallback-session rules from the Antigravity review
skill. Continue only inside an unambiguous Herdr-managed caller context.

For every configured reviewer:

1. Reuse a matching idle agent only when its provider and repository match.
2. Otherwise create a sibling shell pane by splitting the current layout right
   or down with the repository cwd and `--no-focus`. Avoid repeated splits that
   leave unusable pane dimensions.
3. Parse returned pane IDs and keep output attributable to the logical reviewer.

## Start Configured Providers

Verify all model and runtime flags with installed provider help before starting
an agent.

- For `agy`, require the configured model in `agy models` and translate model,
  effort, plan mode, sandbox, and permission configuration into native
  arguments. When `skip_permissions` is `true`, pass
  `--dangerously-skip-permissions` while keeping `--sandbox` enabled; reject a
  configuration that skips permissions without sandboxing.
- For `codex`, translate model and effort into `--model` and
  `model_reasoning_effort`, then enforce `--sandbox read-only`. With
  `approval_policy: never`, translate to `--ask-for-approval never` so Codex
  tool calls do not pause for manual approval while its read-only sandbox stays
  enforced.

Pass native arguments only after the Herdr `--` separator. Do not substitute a
default model when a configured model is unavailable; return `blocked` and name
the invalid configuration.

## Dispatch Independently

1. Submit both completed briefs concurrently when the execution surface
   supports it. Keep stdout, state, correlation, and recovery attributable to
   each reviewer. Do not express concurrency with Bash background syntax in a
   PowerShell pane; use the caller's concurrent tool surface or distinct Herdr
   prompt operations.
2. Use `agent prompt --wait` with the configured timeout. Do not use another
   reviewer's completion to infer that both have settled.
3. For each stalled, timed-out, or blocked reviewer, inspect its state and
   terminal before at most one targeted recovery.
4. Collect both complete reports and validate their request IDs, distinct
   correlation tokens, shared package ID, explicit repository roots,
   fingerprint algorithms, and target fingerprints.
5. Rerun the exact frozen fingerprint command after collection. If it differs,
   abandon the package and return `blocked` before synthesis.
6. If `require_all` is true and either matching report is unavailable, return
   `blocked` instead of synthesizing a single-review verdict.

## Targeted Rebuttal Round

1. Keep the initial pass blind. Open a rebuttal only when the selected profile
   enables it and the collected reports contain a material disagreement that
   is not already resolved by an independently verified hard finding.
2. Let the current agent mediate. Build a narrow disputed-claim package from
   the two reports; do not expose either full report, unrelated findings,
   expected verdict, or provider identity to the other reviewer.
3. Read [`references/rebuttal-brief.md`](references/rebuttal-brief.md), fill a
   fresh correlation token for each reviewer, and ask each reviewer to uphold,
   withdraw, or mark unresolved only that disputed behavior.
4. Keep the target fingerprint and review package ID unchanged. Run at most the
   single configured rebuttal round; never start an open-ended debate or let a
   reviewer edit the repository.
5. Rerun the exact frozen fingerprint command after rebuttal collection. If it
   differs, abandon the package and return `blocked`.
6. Treat a timeout, mismatched rebuttal, or missing evidence as unresolved. Do
   not retry beyond the configured round; let the synthesis contract determine
   whether the final state is `changes-required` or `blocked`.

## Synthesize By Evidence

Apply `references/synthesis-contract.md`. Normalize and deduplicate findings,
verify them against the diff and local contracts, preserve initial-review and
rebuttal attribution. Never use majority voting. A valid hard finding requires
`changes-required` even when the other reviewer approved. Resolve a factual
disagreement through read-only inspection or focused proof; return `blocked`
when essential evidence remains unavailable.

Before returning the base review output, rerun the exact frozen fingerprint
command once more. Return `blocked` on mismatch. Otherwise return the base
review output with exactly one final state and include review
coverage, disagreements, missing evidence, optional improvements, and residual
risk. Keep the current agent read-only unless the human separately requests
fixes. Auto-approved Agy reviewers are review-only by instruction; target
mutation invalidates the package at the mandatory stability gates.
