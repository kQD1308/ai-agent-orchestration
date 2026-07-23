# Project Map Contract

Use this schema for chat output and for `.harness/project-map.md` when the human
explicitly requests a tracked map. Keep it compact enough to load selectively.

## Metadata

Record:

- Generated date.
- Repository revision when Git is available.
- Scope inspected.
- Overall confidence: `high`, `medium`, or `low`.
- Review status. Never label generated content human-reviewed without approval.

## Required Sections

### Repository Shape

State whether the repository is a single workspace, monorepo, infrastructure
repository, library, documentation repository, or an evidence-based combination.

### Workspaces And Boundaries

For each workspace or major boundary, record its path, responsibility, runtime,
framework or platform, callers or consumers, evidence, and confidence.

### Entrypoints And Execution Paths

Record user, operator, job, service, build, or deployment entrypoints and the
main path through the repository where evidence supports it.

### Conventions

Separate mechanically enforced conventions from inferred repeated patterns.
Attach representative file or configuration evidence and confidence to every
material convention.

### Validation Commands

Record exact commands by workspace and purpose: test, lint, type check, build,
run, integration, and operational checks. Include the file or CI job that
defines each command. Do not claim commands passed unless they were run.

### CI, Deployment, And Operations

Summarize relevant pipelines, packaging, deployment, environment, and
observability boundaries without copying secret values.

### Unknowns And Coverage

List contradictions, low-confidence claims, areas not inspected, and questions
whose answers would materially change routing.

## Evidence Rules

- Prefer repository-relative paths and current executable configuration.
- Use `high` confidence for corroborated dependency plus configuration,
  entrypoint, code, or CI evidence.
- Use `medium` confidence for credible but incomplete evidence.
- Use `low` confidence for naming or isolated-pattern hints; do not route a
  specialized skill from low-confidence evidence.
- Current repository evidence overrides stale map content.
- Never store credentials, tokens, private environment values, or generated
  logs in the project map.
