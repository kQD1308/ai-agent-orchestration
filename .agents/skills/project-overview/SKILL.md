---
name: project-overview
description: Inspect an unfamiliar or changed repository to map its workspaces, architecture boundaries, technology stacks, entrypoints, coding conventions, and validation commands from current evidence. Use for project onboarding, before planning work when the affected boundary is unclear, or to check and refresh a stale .harness/project-map.md. Remain read-only unless the human explicitly asks to persist the map.
---

# Project Overview

Build a compact repository map that accelerates routing without replacing
task-specific discovery or current repository evidence.

## Authority And Mode

- Read `AGENTS.md` and `.harness/docs/WORKFLOW.md` first when present.
- Treat an existing `.harness/project-map.md` as orientation, not authority over
  manifests, configuration, code, tests, CI, or explicit human direction.
- Inspect and report in chat by default. Do not create or update repository files
  unless the human explicitly requests persistence.
- Do not inspect secret values, generated output, dependency vendors, caches, or
  large unrelated histories. File names may be used to identify configuration
  surfaces without exposing their contents.

## Inspect The Repository

1. Establish the repository root and read local instruction, product, and
   architecture documents that constrain discovery.
2. Identify workspace boundaries from manifests, lockfiles, workspace
   configuration, directory ownership, entrypoints, and import relationships.
3. Establish each stack from dependency plus configuration, entrypoint, or code
   evidence. Do not infer frameworks from a generic manifest alone.
4. Locate runtime entrypoints, main execution paths, shared packages, external
   boundaries, tests, CI, deployment, and operational configuration.
5. Infer coding conventions only from representative current code and tests.
   Distinguish enforced rules from repeated patterns and isolated examples.
6. Discover exact test, lint, type, build, and run commands from repository
   scripts, configuration, documentation, and CI.
7. Record evidence and confidence for material claims. Keep contradictions and
   unresolved questions visible instead of guessing.

Use `references/project-map-contract.md` for the output schema and persistence
rules.

## Refresh An Existing Map

- Recheck revision-sensitive claims, especially workspace layout, stack,
  entrypoints, ownership boundaries, and validation commands.
- Report additions, removals, contradictions, and confidence changes.
- Preserve reviewed human-owned context unless current evidence contradicts it;
  surface that conflict rather than silently rewriting intent.
- When persistence is authorized, update `.harness/project-map.md` and review its
  diff. Never write generated caches into the tracked map.

## Finish

Return the compact map or refresh diff, the strongest evidence, unresolved
unknowns, and whether persistence was attempted. State which repository areas
were not inspected and avoid claiming complete coverage without evidence.
