# Skill Contract

Use this contract after architecture analysis identifies the affected workspace
and boundary. Skills add execution rules; they do not choose product scope or
override repository-local conventions.

Codex discovers repository skills under `.agents/skills/`. The optional
`project-overview` skill can build or refresh orientation before boundary
analysis, but its map does not replace the task-specific Stack Profile below.

Use `brainstorming` for read-only problem framing, evidence gathering, option
comparison, and debate before a direction is accepted. It must not implement
the selected option or create task artifacts in the same discussion.

## Stack Profile

Build a profile from repository evidence before selecting a framework skill:

```text
Affected Workspace:
Primary Boundary:
Language:
Runtime:
Framework Or Platform:
Package Or Build Manager:
Test, Lint, Type, And Build Tools:
Relevant Conventions:
Evidence:
Confidence: high | medium | low
```

Inspect manifests, dependency entries, lockfiles, framework configuration,
entrypoints, imports, directory ownership, existing tests, and CI commands.
Generic files such as `package.json`, `pyproject.toml`, or `.github/workflows/`
are discovery hints, not framework proof.

## Confidence

- `high`: framework dependency plus configuration, entrypoint, or affected code evidence.
- `medium`: credible dependency or code evidence exists but the affected workspace is uncertain; inspect more context.
- `low`: only generic files or naming hints exist; use core skills and state that no specialized skill was selected.

Do not ask the human for stack information that the repository can establish.
Ask only when the remaining ambiguity would materially change implementation.

## Core Skills

- Use `engineering-execution` for every implementation task.
- Use `code-review` for explicit reviews and for the review gate of every change.

Core skills remain applicable even when no framework skill matches.

## Specialized Routing

| High-confidence affected surface | Primary skill |
| --- | --- |
| Django or DRF app, serializer, view, worker, command, or Django test | `backend-drf` |
| React browser route, component tree, hook, or React client state | `frontend-react` |
| Expo or React Native screen, navigation, lifecycle, or device integration | `mobile-react-native` |
| GitHub Actions, Docker, Kubernetes, Helm, deploy, or runtime config | `devops-k8s` |

In a monorepo, route from the affected workspace rather than the repository's
global stack. Choose one primary specialized skill. Add one supporting skill
only when the accepted outcome crosses that boundary and needs its rules.

## Workflow Skills

`commit-code` and `create-pr` are explicit workflow skills. Use them only when
the human requests a commit, commit message, pull request, or PR content. They
are not selected from the application stack.

When installed by the `full` profile, `captain-lead-orchestration` is an
explicit execution workflow. Use it only when the human names an existing
Harness task and asks for delegated execution. The current agent retains scope,
review, acceptance, and closeout authority while the configured task lead owns
the task's implementation and validation states.

`captain-fleet-orchestration` is the explicit parent-task scheduler. Use it
when the human names an existing Harness parent and requests dependency-aware
child execution. It decides between one lead, sequential fresh leads, and
parallel isolated worktrees; every child still uses the
`captain-lead-orchestration` contract, and the current agent owns integration.

The `antigravity-code-review` and `cross-code-review` skills are explicit
external-review workflows. Use them only when the human requests the
corresponding provider or cross-model review. Read external task-lead, reviewer,
model, and Herdr policy from `.harness/reviewers.json`; do not infer external
dispatch authority from the ordinary mandatory `code-review` gate.

The cross-review, Captain Lead, and Captain Fleet workflows support Windows
PowerShell 5.1 and PowerShell 7 as native caller shells. Keep commands,
environment access, paths, and concurrency native to the current pane rather
than silently falling back to Bash or WSL. Cross-review must use the bundled
PowerShell implementation of `git-review-target-v1` for every stability gate
when its package originates in PowerShell.

## Applicable Rule Compilation

After loading the selected skills, copy only task-relevant rules into the Task
Execution Contract:

```text
Selected Core Skill:
Selected Primary Skill:
Supporting Skill:
Applicable MUST Rules:
Applicable SHOULD Rules:
Repository Convention Overrides:
Required Validation:
```

Review evaluates this compiled contract. Merely naming or reading a skill does
not satisfy it.

## Conflict And Fallback

Current repository behavior and explicit conventions take precedence over a
generic skill preference. Safety, authority, and required proof still apply.
When no specialized skill matches, use core skills, preserve local patterns,
keep the change narrow, and record the missing coverage as a possible harness
delta rather than selecting the closest framework by guesswork.
