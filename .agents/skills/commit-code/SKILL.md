---
name: commit-code
description: Prepare a repository-aligned commit message or create a requested commit after verifying the final diff and validation state. Use only when the human explicitly requests a commit, commit message, or Git-history operation; discover local branch and message conventions before applying a conventional-commit fallback.
---

# Commit Code

Inspect `git status`, the final diff, recent commit subjects, repository
instructions, and validation evidence. Do not include unrelated user changes.

## Message Selection

Use the repository's established message and branch conventions. When no clear
convention exists, use:

```text
<type>(<optional-scope>): <imperative subject>
```

Choose among `feat`, `fix`, `refactor`, `test`, `docs`, `ci`, `build`, `perf`,
and `chore`. Keep the subject concise and describe the actual outcome.

## Commit Gate

Do not create a commit unless the human requested it. Before committing, ensure
the intended files are staged deliberately, required validation is known, and
the worktree does not contain unresolved task failures. Do not switch branches,
rewrite history, or include unrelated files without authorization.

## Output

Report the commit identifier and subject when a commit was created. When only a
message was requested, return the message without mutating Git state.
