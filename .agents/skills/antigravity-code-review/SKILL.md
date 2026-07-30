---
name: antigravity-code-review
description: Dispatch an independent, review-only assessment to the configured Antigravity reviewer through Herdr and reconcile its evidence against the repository quality contract. Use when the human explicitly requests Gemini or Antigravity review, wants a second opinion from the configured Agy model, or selects the antigravity-code-review profile after implementation and validation.
---

# Antigravity Code Review

Use this skill as a provider adapter around the repository's existing review
contract. Keep `.agents/skills/code-review/SKILL.md` and
`.harness/docs/QUALITY.md` authoritative for review quality and verdicts.

## Load Configuration And Contracts

1. Read the applicable `AGENTS.md` files, `.harness/reviewers.json`,
   `.harness/templates/reviewer-brief.md`, `.harness/docs/QUALITY.md`, and the
   base `code-review` skill.
2. Select `profiles.antigravity-code-review` and validate it before resolving a
   session or mutating panes. Require `dispatch` to equal `single`, `synthesizer`
   to equal `current-agent`, `require_all` to equal `true`, and `reviewers` to
   contain exactly one unique logical reviewer.
3. Resolve that reviewer from `reviewers`. Require it to exist, be enabled, use
   `workspace: current-repository`, and configure the supported `agy` provider.
   Reject missing, disabled, duplicate, empty, multiple, or unsupported-provider
   configurations instead of passing them to singular reviewer logic.
4. Treat model, effort, runtime restrictions, timeout, session policy, pane
   policy, `skip_permissions`, and `target_mutation_policy` as configuration.
   When permissions are skipped, require `target_mutation_policy` to equal
   `detect-and-block`. Do not silently substitute another provider or model.

## Freeze The Review Package

1. Prefer a target named by the human. Otherwise review staged, unstaged, and
   untracked changes; when the worktree is clean, establish the branch base
   from repository evidence rather than guessing.
2. Record the repository root, target kind, resolved base and head, and changed
   files. Generate the target fingerprint with the bundled read-only helper
   native to the caller shell: use `scripts/fingerprint-target.ps1` from
   Windows PowerShell or PowerShell 7, and `scripts/fingerprint-target.sh` from
   a POSIX shell. Both implement `git-review-target-v1`; record the exact
   reproduction command and its output. Use `-Head WORKING_TREE` in PowerShell
   or `--head WORKING_TREE` in a POSIX shell for staged, unstaged, and untracked
   changes, and use the resolved head SHA for a commit range. Do not invoke
   Bash, WSL, or a different fingerprint implementation as a silent PowerShell
   fallback. Do not invent or substitute another fingerprint algorithm. Stop
   implementation activity while the review is in flight.
3. Record the accepted outcome, scope, non-goals, applicable contracts,
   implementation summary, exact validation evidence, gaps, request ID, review
   package ID, and a fresh correlation token.
4. Fill every reviewer-brief placeholder. Do not send an expected verdict or
   conclusions from another reviewer.

## Resolve The Current Herdr Session

1. If the configured environment flag equals `1`, require
   `HERDR_WORKSPACE_ID`, `HERDR_TAB_ID`, and `HERDR_PANE_ID`, then use the
   current Herdr context. Do not pass `--session`; use `--current` or an
   injected pane ID for pane operations.
2. If caller context is absent, do not target a focused pane from outside
   Herdr. Follow the configured fallback action by launching
   `herdr --session <fallback_name>` to create or attach the named session, then
   stop and ask the human to resume this skill inside that managed pane.
3. If current-session identity is ambiguous, return `blocked`. Never choose the
   first listed session, stop another session, or delete session state.
4. Verify installed Herdr compatibility and the configured protocol before any
   pane split or agent start.

On Windows, remain in the current PowerShell pane and invoke native executables
with PowerShell argument boundaries (for example, `& herdr ...`). Read Herdr
context from `$env:HERDR_WORKSPACE_ID`, `$env:HERDR_TAB_ID`, and
`$env:HERDR_PANE_ID`; do not translate POSIX exports, command substitution,
process substitution, or shell control operators into the dispatch path.

## Start Or Reuse The Reviewer

1. Inspect live agents. Reuse the configured logical reviewer only when its
   identity, provider, and repository match the frozen package and it is not
   working on another request. Block on a conflicting identity instead of
   creating an ambiguous duplicate.
2. When the reviewer is absent, inspect the current pane layout and split a
   sibling pane right or down, preserve the repository cwd, and use
   `--no-focus`. Read the returned pane ID; do not infer it from layout order.
3. Verify provider flags with the installed `agy` and Herdr help. Require the
   configured model to appear in `agy models`. Translate the configured fields
   into native arguments after the Herdr `--` separator. When
   `skip_permissions` is `true`, pass `--dangerously-skip-permissions` while
   keeping `--sandbox` enabled; omit the permission flag when it is `false` and
   reject non-boolean values or permission skipping without sandboxing. Agy's
   sandbox plus skipped permissions is not an OS-enforced read-only boundary;
   rely on the frozen-target stability gates to detect and block mutation.
4. Start the reviewer with the configured Herdr kind and generated logical
   name. Keep the name within Herdr's accepted syntax and replace
   `{repo_hash8}` with a stable eight-character repository-path hash.

## Dispatch And Collect

1. Wait for an already-working matching reviewer to settle before sending a
   new brief.
2. Submit the complete brief with `agent prompt --wait` and the configured
   timeout. Treat transport delivery and semantic review completion as
   separate facts.
3. On a stalled prompt, timeout, or blocked state, inspect agent state and
   terminal output before one deliberate recovery. Never resend blindly or
   loop.
4. Read the terminal report with `agent read` or bounded
   `pane read --source recent-unwrapped` chunks. If history is incomplete, ask
   the reviewer once to re-emit the report inline in numbered chunks, then
   verify the sequence is complete. Never ask the reviewer to write a file or
   widen its review-only task. Return `blocked` when a complete report cannot
   be recovered.
5. Accept only a report whose explicit request ID, correlation token, review
   package ID, repository root, fingerprint algorithm, and target fingerprint
   fields match the frozen package. Otherwise return `blocked`.
6. Immediately before admitting reports and immediately before the final
   verdict, rerun the exact frozen fingerprint command. If it differs, abandon
   the package and return `blocked`; never synthesize against a changed target.

## Reconcile And Return

Verify every reported hard finding against the actual target and local
contracts. Do not accept or reject a finding because of model identity. Return
the base review format and exactly one state: `approved`, `changes-required`,
or `blocked`. Report missing proof, unreviewed surfaces, and residual risk even
when no hard finding remains.

The current agent remains read-only unless the human separately requests fixes.
Treat Agy as review-only by instruction rather than OS enforcement when
permissions are skipped. Never accept or synthesize a package after its target
fingerprint changes.
