# Backend DRF Skill

## When To Use

Use this skill for Django and Django REST Framework backend services, APIs,
workers, management commands, and test suites.

## Stack Signals

- `pyproject.toml`
- `manage.py`
- `requirements.txt`
- `poetry.lock`
- Django apps, DRF serializers, viewsets, models, tasks, or management commands

## Planning Focus

- Identify the primary Django or DRF boundary that owns the work
- Trace the runtime path from request or job entrypoint to the affected module
- Confirm the nearest tests or checks
- Note any schema, migration, cache, queue, or background-job impact

## Implementation Rules

- Preserve framework conventions already in use
- Keep behavior changes explicit
- Prefer the narrowest backend boundary that solves the task cleanly
- Avoid broad refactors while fixing a narrow backend issue
- Prefer serializer-first validation and viewset-first CRUD patterns when they fit the task
- Keep serializers, services, jobs, and persistence concerns from bleeding into one another without reason

## Validation Commands

- Run the nearest project test command such as `pytest`
- Run lint or type checks only when they are already part of the normal workflow
- Add request-level or job-level proof when unit proof alone is too weak for the changed path

## Review Checklist

- Request handling or job flow is still correct
- Edge cases and error paths were considered
- Shared business rules still behave correctly
- Changed code has credible validation evidence

## Common Risks

- Hidden shared behavior in serializers, services, or helpers
- Cache or async side effects
- Migrations or data assumptions
- Fixing the symptom in the controller while the root cause lives deeper in the backend path
- Treating a DRF workflow endpoint like generic CRUD when it needs custom behavior
