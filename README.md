# AI Agent Orchestration Harness

This repository stores a reusable single-agent harness for engineering work.

The harness is designed to help an agent turn raw requests into scoped,
validated execution without silently filling important gaps too early.

## Core Operating Model

The agent should:

1. Classify the request
2. Surface missing assumptions and tradeoffs
3. Confirm framing with the human
4. Analyze the affected architecture and execution path
5. Plan, execute, validate, and review

The default workflow is:

```text
intake
  -> classify
  -> clarify-debate
  -> confirm
  -> analyze
  -> story (when needed)
  -> plan
  -> execute
  -> validate
  -> review
  -> close
```

`story` is conditional. It is usually required for feature work and usually
skipped for bug fixes, small refactors, and operational tweaks.

## Repository Structure

```text
AGENTS.md
.harness/
  docs/
  skills/
  templates/
  tasks/
  decisions/
```

- `AGENTS.md`: Root entrypoint for the agent
- `.harness/docs/`: Shared workflow, policies, intake, architecture, and quality rules
- `.harness/skills/`: Stack-specific guidance
- `.harness/templates/`: Reusable task artifacts
- `.harness/tasks/`: Task-level records and evidence
- `.harness/decisions/`: Long-lived decisions and lessons

## Task Artifact Layout

Task artifacts should live under `.harness/tasks/TSK-xxx/`.

Typical structure:

```text
.harness/tasks/
  TSK-001/
    task-intake.md
    story.md                # only when Needs Story = yes
    plan.md
    test-evidence.md
    review-checklist.md
```

Use the matching files from `.harness/templates/` to create these artifacts.

## How The Harness Flows

```mermaid
flowchart TD
    A["User Request"] --> B["AGENTS.md"]
    B --> C["HARNESS.md"]
    C --> D["WORKFLOW.md"]
    D --> E["FEATURE_INTAKE.md"]
    E --> F["POLICIES.md"]
    F --> G["Clarify And Confirm"]
    G --> H["ARCHITECTURE.md"]
    H --> I["SKILL_CONTRACT.md"]
    I --> J["Plan / Execute / Validate / Review"]
    J --> K["Task Artifacts And Decisions"]
```

## Main Documents

- [AGENTS.md](/Users/daitran_mac/Desktop/Work/Personal/ai-agent-orchestration/AGENTS.md): Entry guide and task loop
- [.harness/docs/HARNESS.md](/Users/daitran_mac/Desktop/Work/Personal/ai-agent-orchestration/.harness/docs/HARNESS.md): Mental model, source hierarchy, growth rules
- [.harness/docs/WORKFLOW.md](/Users/daitran_mac/Desktop/Work/Personal/ai-agent-orchestration/.harness/docs/WORKFLOW.md): Execution state machine
- [.harness/docs/FEATURE_INTAKE.md](/Users/daitran_mac/Desktop/Work/Personal/ai-agent-orchestration/.harness/docs/FEATURE_INTAKE.md): Task classification and risk handling
- [.harness/docs/POLICIES.md](/Users/daitran_mac/Desktop/Work/Personal/ai-agent-orchestration/.harness/docs/POLICIES.md): Guardrails and human gates
- [.harness/docs/ARCHITECTURE.md](/Users/daitran_mac/Desktop/Work/Personal/ai-agent-orchestration/.harness/docs/ARCHITECTURE.md): How to find the right change surface
- [.harness/docs/SKILL_CONTRACT.md](/Users/daitran_mac/Desktop/Work/Personal/ai-agent-orchestration/.harness/docs/SKILL_CONTRACT.md): How architecture output maps to specialized skills

## Install Into Another Repo

Use the installer script from this repository:

```bash
./scripts/install-harness.sh --target /path/to/project --dry-run
./scripts/install-harness.sh --target /path/to/project
```

Useful options:

- `--dry-run`: preview copied files without writing anything
- `--force`: overwrite existing `AGENTS.md` and `.harness/*`
- `--skip-existing`: skip any files that already exist in the target

Default behavior is safe: existing files are skipped unless `--force` is used.

## Current Direction

This harness takes structural inspiration from
`/Users/daitran_mac/Downloads/harness-experimental-main`, but is being adapted
for a more engineering-execution-oriented workflow that supports feature work,
bug fixes, refactors, and infra or operational tasks across multiple stacks.
