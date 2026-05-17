---
name: create-pr
description: Alias for sentry-skills:pr-writer. Use when users explicitly ask for "create-pr" or reference the legacy skill name. Redirects to the canonical PR writing workflow.
risk: unknown
source: community
---

# Alias: create-pr

This skill name is kept for compatibility.

Use `sentry-skills:pr-writer` as the canonical skill for creating and editing pull requests.

If invoked via `create-pr`, run the same workflow and conventions documented in `sentry-skills:pr-writer`.

## Reliability Notes

1. Do not pass PR body inline via `--body "..."` when text contains markdown/backticks/angle brackets.
Always write content to a file and use `--body-file` to avoid shell parsing errors.

2. Validate GitHub CLI auth/repo access before creating PR:
- `gh auth status`
- `gh repo view <owner>/<repo>`
If either fails, stop and request re-auth or correct account permissions.
