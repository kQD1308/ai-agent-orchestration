---
name: create-pr
description: Draft or create a pull request from the current branch using repository conventions, final diff evidence, and actual validation results. Use only when the human explicitly requests PR content or PR creation; verify GitHub CLI access before remote mutation.
---

# Create Pull Request

Inspect repository instructions, branch history, final diff, task artifacts,
and validation output. Describe the outcome, important changed surfaces,
validation, residual risk, and unattempted work without overstating proof.

## Remote Gate

When creating a PR, verify `gh auth status` and repository access first. Do not
push, change the base branch, or create a remote PR unless the request authorizes
those actions.

Write Markdown bodies to a temporary file and use `gh pr create --body-file`
instead of passing complex content inline through the shell.

## Output

For a draft request, return the title and body only. For remote creation, report
the PR URL, base and head branches, and any validation or access limitation.
