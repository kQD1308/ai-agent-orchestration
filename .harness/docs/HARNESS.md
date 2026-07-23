# Harness

Harness makes a repository legible and operable to engineering agents while
keeping product intent, consequential decisions, and difficult-to-recover risk
under human authority.

The app is what users touch. The harness is the repository map, execution
contracts, skills, tools, and feedback loops that help agents change it safely.

## Mental Model

```text
human intent
  -> compact repository map
  -> adaptive work routing
  -> relevant product and architecture truth
  -> boundary and stack discovery
  -> enforceable execution contract
  -> implementation and executable proof
  -> review, correction, and revalidation
  -> durable decisions and targeted harness improvement
```

## Principles

### Progressive Disclosure

Keep `AGENTS.md` small. Load workflow first, then only the product, architecture,
skill, code, test, and operational material required by the current task state.

### Repository As System Of Record

Current product behavior, architecture decisions, code, tests, CI, runtime
signals, durable task plans, and Git history are inspectable truth. Chat-only
assumptions and generated local state are not durable authority.

An adopted `.harness/project-map.md` may summarize that truth for navigation.
Affected claims still require verification against current repository evidence.

### Observable Outcomes Over Process Records

Tests, builds, application interaction, screenshots, logs, metrics, dry-runs,
and recovery rehearsal can prove behavior. Filled templates explain work but do
not prove it.

### Mechanical Invariants

Encode repeated, objective failures in tests, linters, schemas, dependency
checks, and CI. Keep subjective architecture judgment in review, supported by
clear responsibility and evidence contracts.

### Adaptive Memory

Bounded work uses working context. Durable or decomposed work uses one evolving
task plan. Promote only lasting product or architecture choices into decisions.

### Human Attention

Ask for human judgment only when intent, consequence, authority, recovery, or
validation direction requires it. Agents remain responsible for ordinary
engineering decisions and proof.

## Source Hierarchy

```text
explicit human intent and accepted product direction
  -> current product contract and repository-local instructions
  -> current architecture and lasting decisions
  -> active durable task plan, when required
  -> implementation, tests, CI, and observable runtime behavior
  -> completed task history and generic skill references
```

When sources conflict, prefer current accepted behavior and executable evidence.
Correct stale repository truth rather than adding another parallel source.

## Product And Harness Deltas

Every completed task asks whether it exposed a reusable harness gap. Change the
harness only when the task demonstrates a missing instruction, repeated failure,
mechanically enforceable invariant, or incorrect stack guidance. Avoid creating
process metadata that does not improve future execution or proof.

## Consumer Boundary

A consumer repository tracks its compact harness contract, project map when
adopted, selected skills under `.agents/skills/`, durable plans, and decisions.
It ignores caches, sessions, logs, generated test output, local evidence, and
runtime databases. Generic skills cannot override consumer-owned architecture,
stack conventions, or validation commands.

## Completion

Completion requires the requested outcome, current relevant repository truth,
behavior-appropriate proof, approved review, explicit limitations, and current
durable state when the work needed it.
