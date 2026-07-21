# AI Agent Orchestration Harness

This repository stores a reusable, repository-local engineering harness for
coding agents.

The harness keeps the default interaction simple: a human provides a requirement
and the agent routes the work. Read-only questions stay read-only, bounded
changes avoid durable ceremony, complex requirements are decomposed, and every
implementation is validated and reviewed against an explicit execution contract.

## Flow

```text
request
  -> route request mode and work shape
  -> decompose when outcomes cannot be verified independently
  -> request human judgment only for consequential decisions
  -> analyze boundary and stack evidence
  -> select core and specialized skills
  -> compile applicable rules into the execution contract
  -> plan file responsibilities and proof
  -> execute
  -> validate
  -> review
       approved ---------> close
       changes-required -> fix -> revalidate -> review
       blocked ----------> report blocker
```

Durable memory, human judgment, decomposition, and proof strength are decided
independently. A single risk label does not force every task through the same
amount of process.

## Repository Structure

```text
AGENTS.md
.harness/
  docs/
    WORKFLOW.md
    FEATURE_INTAKE.md
    POLICIES.md
    ARCHITECTURE.md
    EXECUTION.md
    SKILL_CONTRACT.md
    TEST_MATRIX.md
    QUALITY.md
    CONTEXT_RULES.md
  skills/
  templates/
  tasks/
  decisions/
scripts/
tests/
```

- [`AGENTS.md`](AGENTS.md): compact agent entrypoint and context router
- [Workflow](.harness/docs/WORKFLOW.md): canonical states, outputs, gates, and return paths
- [Execution](.harness/docs/EXECUTION.md): maintainability and implementation contract
- [Skill contract](.harness/docs/SKILL_CONTRACT.md): evidence-based stack profile and routing
- [Quality](.harness/docs/QUALITY.md): review outcomes and fix/revalidation loop
- [Validation](.harness/docs/TEST_MATRIX.md): behavior-appropriate proof selection

## Skills

Core skills apply to every change:

- `engineering-execution`
- `code-review`

Supported specialized skills are selected only from high-confidence evidence in
the affected workspace:

- `backend-drf`
- `frontend-react`
- `mobile-react-native`
- `devops-k8s`

`commit-code` and `create-pr` are explicit workflow skills and are not selected
from the application stack. Repository conventions override generic skill
preferences.

Inspect detected skills with:

```bash
scripts/detect-skills.sh --target /path/to/project
```

## Install

Install the latest Harness from the `main` branch into the current directory:

```bash
curl -fsSL "https://raw.githubusercontent.com/kQD1308/ai-agent-orchestration/main/scripts/install.sh?$(date +%s)" | bash
```

The bootstrap downloads the repository snapshot into a temporary directory,
then runs the regular installer with `--target` set to the current directory.
Pass installer options after `bash -s --` when needed:

```bash
curl -fsSL "https://raw.githubusercontent.com/kQD1308/ai-agent-orchestration/main/scripts/install.sh?$(date +%s)" | bash -s -- --profile core --dry-run
```

Preview a detected-stack installation:

```bash
scripts/install-harness.sh --target /path/to/project --dry-run
```

Install the default detected profile:

```bash
scripts/install-harness.sh --target /path/to/project
```

Profiles:

- `core`: workflow, templates, and core execution/review skills
- `detected`: core plus high-confidence skills found in the target; default
- `full`: core plus all bundled stack and explicit workflow skills

Existing harness files are kept by default. The installer appends a marked
Harness block to an existing consumer-owned `AGENTS.md`; `--force` backs up and
refreshes only that block plus harness-owned targets. Source task history,
source decisions, and local runtime state are never copied into consumers.

## Repository State

Track the compact harness contract, selected skills, durable multi-session
plans, and lasting decisions. Ignore generated sessions, caches, logs, local
evidence, test output, and runtime databases.

Bounded changes use a working-context plan and do not create task artifacts.
Durable or decomposed changes use one evolving task directory under
`.harness/tasks/`.

## Validate

Run the repository contract:

```bash
scripts/validate-harness.sh
```

Validation covers documentation invariants, entry-context size, skill metadata
and references, stack-routing fixtures, installer profiles, backup behavior,
dry-run isolation, shell syntax, and whitespace errors.
