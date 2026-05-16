---
name: devops-k8s
description: DevOps and infrastructure execution guidance for CI/CD, GitHub Actions, Docker, Kubernetes YAML, deployment paths, and operational runtime changes. Use when the primary or supporting boundary is a workflow file, Dockerfile, runtime config, deployment manifest, release path, or environment-specific operational surface.
---

# DevOps Kubernetes Skill

## When To Use

Use this skill after the architecture step when the selected primary or
supporting skill is infra-owned.

Read `references/ci-cd-docker-k8s.md` when the task involves GitHub Actions,
Docker optimization, Kubernetes YAML, or shared CI/CD patterns.

## Stack Signals

- `.github/workflows/`
- `Dockerfile`
- `docker-compose*`
- `k8s`, `helm`, or infrastructure manifests
- deploy or runtime config files

## Planning Focus

- Identify the execution environment
- Identify rollout, credential, and rollback impact
- Confirm whether the change affects config, pipeline, runtime, deploy path, or release path
- Choose the nearest static validation or dry-run
- Decide whether the change should stay local or be factored into a reusable action or reusable workflow

## Implementation Rules

- Keep operational changes explicit and reversible
- Preserve existing deployment conventions
- Prefer observable, low-blast-radius changes
- Keep CI/CD workflows short, focused, and fast
- Reuse repeated logic through composite actions or reusable workflows when the pattern is clearly repeated
- Optimize Dockerfiles for build time and image size; use multi-stage builds when they reduce weight or isolate build dependencies cleanly
- Keep Kubernetes YAML explicit, environment-aware, and scoped to the intended runtime surface
- Separate environment-specific edits from generic deployment logic when possible
- Do not treat missing runtime access as proof that the change is safe

## Validation Commands

- Run lint, syntax checks, dry-runs, or workflow validation when available
- Validate the smallest affected deploy or release path first
- If live validation is impossible, state the exact missing environment dependency
- Record the proof boundary clearly: config syntax, workflow shape, Docker build path, deploy path, or runtime verification

## Review Checklist

- Rollout path and rollback path are clear
- Config changes are scoped to the intended environment
- Evidence matches the operational risk
- Secrets, credentials, and environment assumptions are explicit
- Reusable CI/CD logic was factored out only when repetition justified it
- Docker and Kubernetes changes are optimized without obscuring operational clarity

## Common Risks

- Environment-specific drift
- Secrets or credentials assumptions
- CI behavior that differs from local execution
- Making pipeline changes without a clear rollback or ownership boundary
- Over-abstracting a workflow before repetition actually exists
- Shipping oversized or slow-building Docker images because build stages were not considered carefully

## Required Inputs

- Confirmed task framing and target environment
- Primary boundary and supporting boundary, if any
- Known rollout, rollback, or release constraints

## Input Validation Policy

- Do not assume deployment environment details that were not confirmed
- Ask when rollout ownership, rollback path, or runtime expectations are unclear
- Ask before introducing reusable workflow abstractions that could affect multiple pipelines

## Output Contract

Always be able to summarize:

1. Affected Operational Surface
2. Environment And Rollout Impact
3. Reuse Decision For CI/CD Logic
4. Validation Coverage
5. Remaining Risks

## Definition Of Done

Mark complete only when:

- The operational change is implemented within the confirmed scope
- Validation matches the affected workflow, Docker, or runtime surface
- Rollout and rollback expectations are explicit
- Reuse abstractions are added only when justified
- Remaining runtime or environment risk is explicit

## Boundary

Do:

- Implement CI/CD, Docker, Kubernetes, and deployment-path changes aligned to existing repo patterns

Do not:

- Expand a local operational task into broad platform redesign without approval
- Introduce shared workflow abstraction when the repetition case is still weak
- Treat static validation as full production proof when runtime behavior remains unverified
