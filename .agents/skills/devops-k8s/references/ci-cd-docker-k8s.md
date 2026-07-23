# CI/CD, Docker, And Kubernetes Reference

Use this reference when the target repo's infra boundary is mainly GitHub
Actions, Docker build flow, and Kubernetes YAML.

## GitHub Actions Rules

- Keep workflows short and focused on the actual release or validation path
- Avoid adding unnecessary jobs or steps that increase execution time without meaningful proof
- Reuse repeated logic with composite actions or reusable workflows when the same pattern appears across multiple workflows
- Prefer clear step boundaries so failures are easy to localize
- Keep cache usage explicit and safe; do not let cache hits skip required installation or validation work

## CI/CD Performance Rules

- Optimize for fast feedback on the primary path
- Keep heavy checks out of lightweight validation paths unless they are required
- Prefer splitting fast proof and slower proof logically rather than running everything in one long workflow
- Remove redundant setup when the same environment can be reused safely

## Docker Rules

- Optimize for smaller images and faster builds
- Use multi-stage builds when build tooling should not ship in the final image
- Keep the runtime image focused on what is needed to run, not build
- Order layers to preserve cache usefulness
- Avoid copying unnecessary files into the build context or runtime image

## Kubernetes YAML Rules

- Keep manifests explicit and environment-aware
- Scope changes to the smallest affected deployment surface
- Make rollout strategy, probes, resources, and env wiring easy to inspect
- Prefer clear config over clever templating when debugging or operations would suffer
- Call out when YAML changes require coordinated runtime or secret updates

## Validation Examples

- GitHub Actions: syntax or workflow validation, focused job run, or dry-run equivalent
- Docker: build path validation, target-stage build, image-size check when relevant
- Kubernetes: lint, template render, dry-run, or environment-specific validation when available
