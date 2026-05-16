---
name: commit-code
description: 'Create commit messages following Sentry conventions. Use when committing code changes, writing commit messages, or formatting git history. Follows conventional commits.'
risk: safe
date_added: '2026-02-27'
---

# Sentry Commit Messages

Follow these conventions when creating commits for Sentry projects.

## When to Use This Skill

Use this skill when:

- Committing code changes
- Writing commit messages
- Formatting git history
- Following Sentry commit conventions

## Prerequisites

Before committing, ensure you're working on a feature branch. You must NEVER commit directly
to `main` or `master` branches.

```bash
# Check current branch
git branch --show-current
```

If you're on `main` or `master`, you MUST create a new branch first:

```bash
# Create and switch to a new branch
git checkout -b <type>/<short-description>
```

Branch naming should follow `<type>/<short-description>` where type matches the commit type:
`feat/add-user-auth`, `fix/null-pointer-error`, `ref/extract-validation`.

Accepted branch prefixes:
`bugfix`, `bug`, `hotfix`, `fix`, `feature`, `feat`, `refactor`, `chore`, `dependabot`.

## Format

```
<type>(<scope>): <subject>
```

The header is required. Scope is optional. Keep lines under 100 characters.

## Commit Types

| Type | Purpose |
|------|---------|
| `feat` | New feature |
| `fix` | Bug fix |
| `ref` | Refactoring (no behavior change) |
| `perf` | Performance improvement |
| `test` | Test additions or corrections |
| `ci` | CI configuration |
| `docs` | Documentation only |
| `chore` | Maintenance tasks |
| `style` | Code formatting (no logic change) |
| `build` | Dependencies / tools |

## Subject Line Rules

- Use imperative, present tense: "Add feature" not "Added feature"
- Capitalize first letter
- No period at the end
- Maximum 50 characters

## Examples

### Simple fix

```
fix(api): Handle null response in user endpoint
```

### Feature with scope

```
feat(alerts): Reply to alert updates in Slack thread
```

### Refactor

```
ref: Extract common validation logic to shared module
```

### Breaking change

```
feat(api)!: Remove deprecated v1 endpoints
```

## Principles

- Each commit should be a single, stable change
- Commits should be independently reviewable
- The repository should be in a working state after each commit
- NEVER use bodies or verbose description blocks unless strictly required for breaking changes.
  Keep it short and technical.

## References

- [Sentry Commit Messages](https://develop.sentry.dev/engineering-practices/commit-messages/)
