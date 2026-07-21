---
name: backend-drf
description: Implement and review Django and Django REST Framework APIs, applications, workers, management commands, serializers, models, services, and tests. Use only when the affected workspace has high-confidence Django or DRF dependency and code evidence; do not use for generic Python or unrelated backend services.
---

# Backend DRF

## Required Inputs

- Confirmed outcome and affected Django workspace.
- Runtime path from request, job, or command entrypoint.
- Relevant model, serializer, view, service, task, and test conventions.
- Migration, transaction, cache, queue, and permission impact.

## MUST Rules

- Preserve the repository's Django and DRF conventions.
- Validate untrusted request and command input at the boundary.
- Keep authorization and object-access rules explicit and covered by negative proof.
- Keep transaction, migration, and async side effects explicit.
- Put stable business rules in the repository's established domain or service
  boundary rather than duplicating them across views or serializers.
- Add request-, job-, or command-level proof when unit proof cannot establish
  the changed behavior.

## SHOULD Rules

- Prefer the narrowest owning Django app and local fix.
- Use serializer-first validation and viewset CRUD only when they fit the behavior.
- Separate request mapping, orchestration, stable rules, and persistence when
  combining them would create multiple responsibilities.
- Check query shape and shared serializer behavior when list or relation access changes.

## Validation

Discover commands from the repository. Run the nearest tests plus lint, type,
schema, migration, or request checks already required by the changed surface.
State explicitly when database, queue, cache, provider, or production-like
proof is unavailable.

## Reject When

- The fix addresses only a controller symptom while the known root cause remains.
- Permission, migration, transaction, or async behavior changed without matching proof.
- A workflow endpoint was forced into generic CRUD at the cost of clear behavior.
- Applicable hard execution rules remain unresolved.

## Output Contract

Report the affected Django boundary, execution path, file responsibilities,
applicable rules, proof coverage, and remaining backend risk.
