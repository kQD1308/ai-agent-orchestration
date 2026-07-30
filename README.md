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

The `full` profile also installs explicit Herdr workflows:

- `captain-lead-orchestration` dispatches one existing Harness task to a fresh
  Codex task lead in the current Herdr workspace. The seeded lead uses
  `gpt-5.6-terra` with high reasoning effort; the calling agent supervises the
  Harness states and retains review and closeout authority.
- `captain-fleet-orchestration` analyzes a Harness parent, orders children by
  dependencies, critical path, and risk, then chooses a single lead,
  sequential fresh leads, or parallel leads in isolated Git worktrees. Every
  child receives a new Terra High lead and the caller owns integration proof.

- `antigravity-code-review` dispatches one configured Gemini reviewer.
- `cross-code-review` dispatches configured GPT and Gemini reviewers in
  parallel, optionally runs one targeted rebuttal round for material
  disagreements, then reconciles findings by evidence instead of voting.

These workflows read provider and model settings from
`.harness/reviewers.json` and require a Herdr-managed caller context before
dispatch. The full installer seeds this consumer-owned config once and
preserves local model choices on later installs, including `--force` refreshes.
The task lead receives workspace-write access only for its authorized Harness
task. The seeded Agy reviewer keeps sandboxing enabled and skips interactive
permission prompts. This combination is review-only by instruction, not an
OS-enforced read-only filesystem; the workflow recomputes the frozen target
fingerprint after external execution and blocks on any mutation. The seeded
Codex reviewer uses `approval_policy: never` (translated to
`--ask-for-approval never`) together with an enforced read-only sandbox.

Inspect detected skills with:

```bash
scripts/detect-skills.sh --target /path/to/project
```

## Install

### macOS/Linux (Bash)

Install the latest Harness from the `main` branch into the current directory
using the default `detected` profile:

```bash
curl -fsSL "https://raw.githubusercontent.com/kQD1308/ai-agent-orchestration/main/scripts/install.sh?$(date +%s)" | bash
```

Install everything, including all bundled skills and the external-review
configuration:

```bash
curl -fsSL "https://raw.githubusercontent.com/kQD1308/ai-agent-orchestration/main/scripts/install.sh?$(date +%s)" | bash -s -- --profile full
```

From a local clone, specify the target directory explicitly:

```bash
scripts/install-harness.sh --target /path/to/project --profile full
```

Pass remote-installer options after `bash -s --`. The remote bootstrap uses the
current directory when `--target` is omitted; the local installer requires it.

| Option | Description |
| --- | --- |
| `--target PATH`, `--directory PATH` | Install into `PATH`. |
| `--profile core\|detected\|full` | Select the payload profile; defaults to `detected`. |
| `--dry-run` | Preview changes without writing files. |
| `--force` | Back up and refresh Harness-owned files and the Harness block in `AGENTS.md`. |
| `--skip-existing` | Keep existing files; this is the default behavior. |
| `--help` | Show installer help. |

### Windows (PowerShell 5.1+ / PowerShell 7)

Install everything, including all bundled skills and the external-review
configuration. `-Yes` skips the interactive confirmation:

```powershell
& ([scriptblock]::Create((irm "https://raw.githubusercontent.com/kQD1308/ai-agent-orchestration/main/scripts/install-harness.ps1"))) -Profile full -Yes
```

From a local clone:

```powershell
.\scripts\install-harness.ps1 -Target C:\path\to\project -Profile full -Yes
```

The remote PowerShell command downloads a repository snapshot; the local script
reuses the clone. `-Target` defaults to the current directory.

The full profile's `cross-code-review`, `captain-lead-orchestration`, and
`captain-fleet-orchestration` workflows run natively in Windows PowerShell 5.1
and PowerShell 7 when Herdr, Git, Codex, and the configured reviewer providers
are available. Cross-review selects the bundled
`fingerprint-target.ps1` helper and does not require Git Bash or WSL. Captain
Fleet passes Windows and UNC worktree paths as native arguments rather than
shell command strings.

| Option | Description |
| --- | --- |
| `-Target PATH`, `-Directory PATH` | Install into `PATH`; defaults to the current directory. |
| `-Profile core\|detected\|full` | Select the payload profile; defaults to `detected`. |
| `-DryRun` | Preview changes without writing files. |
| `-Force` | Back up and refresh Harness-owned files and the Harness block in `AGENTS.md`. |
| `-SkipExisting` | Keep existing files; this is the default behavior. |
| `-Yes` | Skip the interactive confirmation. |

### Profiles and installer behavior

- `core`: core workflow, review, project overview, and brainstorming skills
- `detected`: `core` plus high-confidence stack skills detected in the target;
  this is the default
- `full`: all bundled stack and workflow skills plus
  `.harness/reviewers.json`

Existing Harness files are kept by default. The consumer-owned task-lead and
reviewer settings in `.harness/reviewers.json` are preserved, including during
forced refreshes. Do
not combine `--force` with `--skip-existing`, or `-Force` with
`-SkipExisting`.

An existing full-profile consumer must add the
`profiles.captain-lead-orchestration`, `profiles.captain-fleet-orchestration`,
and `task_leads.captain` entries manually before invoking the new workflows;
the installer does not overwrite its consumer-owned configuration.

The installer appends a marked Harness block to an existing consumer-owned
`AGENTS.md`. Force mode backs up and refreshes only that block plus selected
same-named skills and Harness-owned targets, and removes the backed-up legacy
`.harness/skills` payload. Source task history, source decisions, and local
runtime state are never copied into consumers.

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
