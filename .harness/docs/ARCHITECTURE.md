# Architecture

Use this document during the `analyze` step of the workflow.

Its purpose is not to force one system design. Its purpose is to help the
agent locate the correct implementation boundary before planning or editing.

## Discovery Before Shape

Before proposing implementation shape or choosing a change surface, identify:

- The primary user or operator surface
- The main execution path for the requested behavior
- The affected architecture layer or runtime boundary
- The module, route, service, or component that most likely owns the work
- The shared surfaces that could widen blast radius
- The smallest credible validation path for the affected area

Do not jump from request wording straight into file edits.

## Task-To-Boundary Mapping

Different task types should drive different architectural analysis.

### Feature

For feature work, identify:

- The primary boundary that should own the new capability
- Any secondary boundaries needed to support it
- The contract between those boundaries
- What is explicitly out of scope for this change

### Bugfix

For bug fixes, identify:

- Where the incorrect behavior is introduced
- Which layer is the root cause versus only showing symptoms
- The narrowest boundary that can correct the issue cleanly

### Refactor

For refactors, identify:

- Which responsibility boundary is currently unclear or overloaded
- What behavior must remain unchanged
- How far the refactor can go before it becomes redesign

### Infra-Ops

For infra or operational work, identify:

- Whether the change lives in config, pipeline, runtime, deploy path, or environment
- Which environment is affected
- What rollout and rollback boundaries exist

## Layer-First Analysis

When the task touches code, determine which layer owns the work first.

Typical layers may include:

- Interface or UI surface
- Route, controller, or request handler
- Application or feature service
- Domain logic or shared business rule
- Data access or persistence layer
- Infrastructure or deployment surface

Choose the closest layer that can solve the problem cleanly.

## Boundary Rules

- Prefer local fixes before shared abstractions.
- Do not cross into adjacent layers unless the current layer cannot solve the problem correctly.
- Do not broaden the change into a redesign unless the human confirms the direction.
- For feature work, define the primary and secondary boundaries before selecting skills.
- For refactors, preserve behavior unless a behavior change is explicitly confirmed.

## Change Surface Rules

Before editing, the agent should be able to state:

- `Task Type`
- `Primary Boundary`
- `Secondary Boundary`, if any
- `Primary Change Surface`
- `Execution Path`
- `Shared Risk`
- `Recommended Skill`
- `Supporting Skill`, if any
- `Why This Boundary Owns The Work`

If the agent cannot state these clearly, it should stay in `clarify-debate` or
continue analysis before moving to `plan`.

## Output Contract

At the end of the architecture step, the agent should be able to produce a
short summary like:

```text
Task Type: Feature
Primary Boundary: Frontend admin users page
Secondary Boundary: Backend users listing API
Primary Change Surface: Admin route, table state, API query layer
Execution Path: Admin request -> users page -> users query -> list API -> response mapping
Shared Risk: Auth and role boundary may affect visibility rules
Recommended Skill: frontend-react
Supporting Skill: backend-drf
Why This Boundary Owns The Work: The requested capability is user-facing and starts at the admin UI, with backend support needed only for data retrieval
```
