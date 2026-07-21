# Story

## Goal

Make the harness produce higher-quality, maintainable engineering changes without
forcing small requests through unnecessary process.

## Target User Or Operator

- An engineer who gives an agent a raw requirement in a consumer repository.
- An agent that must discover the affected stack and execute within repository conventions.

## Included Behavior

- Route read-only, bounded, and durable work differently.
- Decompose oversized requirements into independently verifiable child tasks.
- Select skills from repository evidence and the affected boundary.
- Convert applicable skill rules into an execution contract.
- Review correctness, structure, validation, and skill compliance.
- Return failed review findings to execution and revalidation.
- Install a small core payload plus detected or full skill profiles.
- Validate the harness with executable repository tests.

## Out Of Scope

- Multi-agent PO, developer, and QA orchestration.
- Slash commands.
- SQLite or another workflow control plane.
- Automatic semantic analysis of code responsibilities.
- Consumer-specific CI commands that do not exist yet.

## Primary Boundary

- Repository-local engineering workflow and execution contract.

## Supporting Boundaries

- Skill routing and specialized skill contracts.
- Installer payload and shell-based contract validation.

## Success Criteria

- A fresh agent can follow a compact entrypoint and retrieve only required context.
- A hard skill rule cannot be silently ignored at review or close.
- A complex parent cannot close before child tasks and integration proof complete.
- Consumer installation is portable and excludes source task history and local state.
- Validation scripts fail on broken skill metadata, references, routing, or payload behavior.

## Risks

- Too many new rules could recreate the ceremony being removed.
- Mechanical line-count checks could encourage arbitrary file splitting.
- Stack detection could produce false positives in mixed repositories.
- Installer changes could overwrite consumer-owned instructions without recovery.
