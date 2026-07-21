# Architecture Analysis

Use this document after intake and before skill selection or editing. The goal
is to locate the smallest correct ownership boundary, not to impose one generic
application architecture.

## Discovery Before Shape

Identify:

- The observable user or operator surface.
- The runtime entrypoint and main execution path.
- The layer and module that currently own the behavior.
- Inputs crossing trust, type, process, network, or persistence boundaries.
- Shared callers and consumers that could widen blast radius.
- Existing tests, tools, and observable proof near the behavior.
- Repository conventions and lasting decisions that constrain the change.

Do not infer a framework from a generic manifest or jump from request wording
straight to a target filename.

## Task-Specific Analysis

### Feature

- Define the primary capability owner and any supporting boundaries.
- Define contracts between boundaries and explicit non-goals.
- Identify user-visible states, failure behavior, and integration proof.

### Bugfix

- Reproduce or locate where incorrect behavior is introduced.
- Separate the root cause from the layer that only displays the symptom.
- Identify the narrowest regression proof.

### Refactor

- Name the overloaded or unclear responsibility.
- State the behavior and contracts that must remain unchanged.
- Define how the new structure improves ownership or dependency direction.

### Infra-Ops

- Identify config, pipeline, build, deploy, runtime, and environment ownership.
- Define rollout, rollback, observability, and missing runtime access.

## Change Map

Before planning, produce:

```text
Observable Outcome:
Primary Boundary:
Supporting Boundary:
Execution Path:
Primary Change Surface:
Shared Callers Or Consumers:
Boundary Inputs And Outputs:
Files Likely To Change:
Responsibility Of Each File:
Reuse Or New-Abstraction Decision:
Proof Path:
Residual Unknowns:
```

For bounded tasks this can remain in working context. Durable work records it
in the task plan.

## Boundary Rules

- Prefer local ownership before shared abstraction.
- Inner business rules should not depend on UI, transport, persistence clients,
  or provider payload shapes when the repository already separates those concerns.
- Parse and validate untrusted or untyped input at its boundary.
- Keep orchestration separate from stable rules when that improves testability.
- Preserve existing dependency direction unless architecture change is approved.
- Do not create folders or layers merely to match a generic template.

## File Responsibility Review

For every new or substantially changed file, state its primary responsibility
and callers. Plan a split when a file gains unrelated reasons to change, mixes
multiple architecture boundaries, duplicates rules, or becomes difficult to
test independently. Use file size as a signal only; follow `EXECUTION.md` for
the split and exception contract.

## Decomposition Check

If the change map contains multiple observable outcomes, multiple primary
owners, independent rollback boundaries, or incompatible proof paths, return
to `decompose` before detailed planning.

## Skill Handoff

Architecture analysis provides `Primary Boundary`, `Supporting Boundary`,
`Affected Workspace`, and stack evidence to `SKILL_CONTRACT.md`. Skill choice
cannot change the accepted architecture direction or widen scope by itself.
