---
name: devops-k8s
description: Implement and review GitHub Actions, Docker, Kubernetes, Helm, deployment, release, runtime configuration, and operational changes. Use only for affected infra surfaces confirmed by workflow, Dockerfile, manifest, chart, deploy, or runtime evidence; apply only the relevant platform sections.
---

# DevOps And Kubernetes

Read `references/ci-cd-docker-k8s.md` and apply only the detected GitHub Actions,
Docker, or Kubernetes sections.

## Required Inputs

- Confirmed operational outcome, environment, and affected surface.
- Existing build, deploy, config, secret, rollout, rollback, and observability conventions.
- Available static, dry-run, environment, and recovery proof.

## MUST Rules

- Keep operational changes explicit, scoped, observable, and recoverable.
- Preserve environment separation and secret-handling boundaries.
- Define rollout and rollback for production-impacting behavior.
- Do not treat static validation or missing runtime access as production proof.
- Keep cache and optimization changes from skipping required installation or proof.

## SHOULD Rules

- Prefer fast feedback and the smallest affected operational path.
- Reuse workflow or deployment logic only when repetition and ownership justify it.
- Keep Docker runtime images focused and Kubernetes manifests inspectable.
- Prefer clear operational configuration over abstraction that obscures failures.

## Validation

Discover available lint, syntax, template, build, dry-run, deploy, and recovery
commands. Record whether evidence covers configuration shape, build path,
deployment path, runtime behavior, or production behavior.

## Reject When

- Environment, secret, rollout, or rollback assumptions remain implicit.
- Shared pipeline behavior widened without approval and consumer proof.
- Static proof is reported as runtime or production proof.
- Applicable hard execution rules remain unresolved.

## Output Contract

Report the operational surface, environment impact, reuse decision, rollout and
rollback, validation boundary, and remaining runtime risk.
