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
  -> use the project map or project-overview when orientation is needed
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
  templates/
  tasks/
  decisions/
.agents/
  skills/
scripts/
tests/
```

- [`AGENTS.md`](AGENTS.md): compact agent entrypoint and context router
- [Workflow](.harness/docs/WORKFLOW.md): canonical states, outputs, gates, and return paths
- [Execution](.harness/docs/EXECUTION.md): maintainability and implementation contract
- [Skill contract](.harness/docs/SKILL_CONTRACT.md): evidence-based stack profile and routing
- [Quality](.harness/docs/QUALITY.md): review outcomes and fix/revalidation loop
- [Validation](.harness/docs/TEST_MATRIX.md): behavior-appropriate proof selection

Codex discovers the installed workflows under `.agents/skills/`. The
`project-overview` skill can map repository layout, stacks, conventions, and
validation commands into an adopted `.harness/project-map.md` when requested.

## Skills

Core skills apply to every change:

- `engineering-execution`
- `code-review`

For a problem that still needs exploration, invoke `$brainstorming`. It
challenges assumptions, researches relevant practice, compares options and
trade-offs, and surfaces risks without editing code or creating task artifacts.
An implementation request must be made separately after a direction is chosen.

After a task is complete, invoke `$code-review` to review the current changes
for correctness, regressions, maintainability, repository conventions, selected
skill compliance, and validation gaps. Core reviews remain read-only unless
fixes are explicitly requested.

Repository orientation is available explicitly as `$project-overview` or from
the `/skills` picker. It remains read-only unless asked to persist or refresh a
project map.

Supported specialized skills are selected only from high-confidence evidence in
the affected workspace:

- `backend-drf`
- `frontend-react`
- `mobile-react-native`
- `devops-k8s`

`commit-code` and `create-pr` are explicit workflow skills and are not selected
from the application stack. Repository conventions override generic skill
preferences.

The `full` profile also installs explicit external-review workflows:

- `antigravity-code-review` dispatches one configured Gemini reviewer.
- `cross-code-review` dispatches configured GPT and Gemini reviewers in
  parallel, optionally runs one targeted rebuttal round for material
  disagreements, then reconciles findings by evidence instead of voting.

Both workflows read provider and model settings from
`.harness/reviewers.json`, require a Herdr-managed caller context before review
dispatch, and keep the current synthesizing agent read-only unless fixes are
requested separately. The full installer seeds this consumer-owned config once
and preserves local model choices on later installs, including `--force`
refreshes. The seeded Agy reviewer keeps sandboxing enabled and skips
interactive permission prompts. This combination is review-only by instruction,
not an OS-enforced read-only filesystem; the workflow recomputes the frozen
target fingerprint after external execution and blocks on any mutation. The
seeded Codex reviewer uses `approval_policy: never` (translated to
`--ask-for-approval never`) together with an enforced read-only sandbox.

Inspect detected skills with:

```bash
scripts/detect-skills.sh --target /path/to/project
```

## Install

Install the latest Harness from the `main` branch into the current directory:

```bash
curl -fsSL "https://raw.githubusercontent.com/kQD1308/ai-agent-orchestration/main/scripts/install.sh?$(date +%s)" | bash
```

From Windows PowerShell 5.1 or PowerShell 7, run the equivalent single-script
installer and confirm non-interactively with `-Yes`:

```powershell
& ([scriptblock]::Create((irm "https://raw.githubusercontent.com/kQD1308/ai-agent-orchestration/main/scripts/install-harness.ps1"))) -Yes
```

The PowerShell script downloads the repository snapshot when invoked through
`irm`; when run from a clone it reuses the local payload. It accepts `-Target`,
`-Profile core|detected|full`, `-DryRun`, `-Force`, and `-SkipExisting`:

```powershell
& ([scriptblock]::Create((irm "https://raw.githubusercontent.com/kQD1308/ai-agent-orchestration/main/scripts/install-harness.ps1"))) -Profile core -DryRun -Yes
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

From a local clone on Windows:

```powershell
.\scripts\install-harness.ps1 -Target C:\path\to\project -Yes
```

Profiles:

- `core`: workflow, templates, execution/review, project overview, and brainstorming skills
- `detected`: core plus high-confidence skills found in the target; default
- `full`: core plus all bundled stack and explicit workflow skills, including
  the optional external-review profiles

Existing harness files are kept by default. The installer appends a marked
Harness block to an existing consumer-owned `AGENTS.md`; `--force` backs up and
refreshes only that block plus selected same-named skills and harness-owned
targets, and removes the backed-up legacy `.harness/skills` payload. Source task
history, source decisions, and local runtime state are never copied into
consumers.

## Repository State

Track the compact harness contract, selected skills under `.agents/skills/`, an
adopted project map, durable multi-session plans, and lasting decisions. Ignore
generated sessions, caches, logs, local evidence, test output, and runtime
databases.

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
dry-run isolation, Bash and PowerShell installer contracts, shell syntax, and
whitespace errors. PowerShell runtime tests run automatically when `pwsh` is
available.
