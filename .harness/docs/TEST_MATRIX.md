# Validation Selection

Choose proof from the affected behavior. Harness fields and self-reported
checklists describe evidence; they do not replace executable or observable proof.

## Proof Levels

| Level | Purpose |
| --- | --- |
| `quick` | Narrow syntax, lint, type, unit, or manual check close to a local change |
| `focused` | Behavior, integration, contract, regression, or user-flow proof |
| `operational` | Environment, rollout, recovery, release, performance, or runtime proof |

Proof level is independent from durable planning and human judgment.

## Selection By Behavior

| Changed behavior | Minimum credible proof |
| --- | --- |
| Docs or repository contract | Proofread plus link, contract, or fixture test when mechanically checkable |
| Pure rule or local logic | Focused unit or executable example |
| Bugfix | Reproduction or failure evidence, corrected path, nearby regression check |
| Shared business rule | Unit plus focused consumer or integration proof |
| UI or mobile flow | Lint/type/build as available plus interaction proof for changed states |
| API or public contract | Request/contract proof and affected consumer compatibility |
| Persistence or migration | Integration/data-shape proof and recovery or rollback evidence |
| External or async system | Adapter/contract proof, failure behavior, integration boundary evidence |
| CI, deploy, or runtime | Static validation plus dry-run, rollout, recovery, or environment proof as applicable |
| Performance or reliability claim | Representative measurement with stated environment and baseline |

## Strengthening Triggers

Add stronger proof for auth, authorization, privacy, security, public contracts,
data changes, external systems, multiple layers, production paths, weak nearby
coverage, or a large regression surface. Do not escalate every task by habit.

## Validation Contract

Record:

- Exact command, check, interaction, or observation.
- Pass, fail, or unavailable result.
- Behavior and boundary covered.
- Relevant environment or fixture.
- Skipped proof and concrete reason.
- Residual behavior that remains unproven.

Never claim a command ran when it was inferred from a skill or reference. Use
repository scripts and configuration to discover commands. When no credible
proof exists, state the gap and decide whether it blocks completion.

## Parent Validation

Each child task proves its own outcome. A decomposed parent also requires
integration proof across child contracts and confirmation that sequencing,
migrations, or shared behavior did not leave an incomplete intermediate state.

## Validation Failure

A failed required check returns to execution. After correction, rerun the
failed check, affected focused proof, and repository-required gates before
review. Missing optional proof may remain residual risk; missing required proof
blocks approval.
