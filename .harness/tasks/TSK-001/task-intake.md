# Task Intake

## Request

Upgrade the reusable engineering harness so execution quality is enforceable,
large requirements are decomposed, skills are selected from repository evidence,
and consumer repositories receive only the appropriate tracked payload.

## Request Mode

- implementation

## Task Type

- feature

## Likely Stack

- mixed: repository workflow, Markdown skills, Bash installer and validation

## Work Shape

- durable planned change

## Risk And Judgment

- Architecture direction changes across workflow, policy, skills, artifacts, and installation.
- Human approval received in the conversation before implementation.

## Constraints

- Keep single-agent execution as the default.
- Do not introduce a workflow database, slash-command dependency, or mandatory agent team.
- Keep bounded tasks lightweight.
- Preserve repository-local reproducibility for consumers.

## Unknowns

- Real-world compliance gains require later evaluation on representative consumer tasks.

## Success Criteria

- Workflow states have explicit contracts and return paths.
- Large requirements have a decomposition gate.
- Selected skills produce enforceable task rules used by plan, execution, and review.
- Review findings require fix and revalidation before close.
- Skill routing uses stack evidence and confidence.
- Installer supports core, detected, and full profiles without copying task history.
- Local runtime state is ignored while durable repository truth remains tracked.
- Executable tests cover documentation contracts, skill routing, and installer modes.

## Decomposition Decision

- One durable task with coherent workstreams. Runtime team orchestration,
  commands, and a workflow database remain separate future outcomes.

## Human Judgment Decision

- Required and received for the workflow, policy, skill-selection, and
  installation architecture direction.

## Proof Decision

- Focused repository contract, routing fixture, installer-mode, and skill-schema proof.

## Next Step

- Implement the accepted story and plan, then record validation evidence.
