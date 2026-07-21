# Validation Evidence

## Proof Decision

- focused

## Observable Outcome And Boundary

- Prove the Flow v2 repository contract, supported skill routing, portable skill
  metadata, and safe consumer installation behavior.

## Evidence

| Command, Check, Or Interaction | Result | Behavior Covered | Environment Or Fixture |
| --- | --- | --- | --- |
| `scripts/validate-harness.sh` | pass | Docs contract, routing, installer, syntax, diff whitespace | Local macOS shell |
| `quick_validate.py` for all eight skill directories | pass | Required skill frontmatter and structure | System skill validator |
| `tests/test-skill-routing.sh` | pass | Unknown fallback, Django, React, Expo, infra, monorepo evidence | Temporary repository fixtures |
| `tests/test-install-harness.sh` | pass | Core/detected/full payloads, AGENTS merge, repeated backups, dry-run isolation | Temporary consumer repositories |
| `bash -n` for `scripts/*.sh` and `tests/*.sh` | pass | Shell parse validity | Local Bash |
| `git diff --check` | pass | Whitespace and patch integrity | Current worktree |

## Failed Checks And Corrections

- Contract assertions initially depended on Markdown line wrapping; assertions
  were changed to stable semantic phrases.
- Detector initially returned failure when no manifest matched under `pipefail`;
  the no-match path now returns an empty successful result.
- Bash 3 treated an empty skill array as unbound; installer now guards with an
  explicit selected-skill count.
- Review found that existing consumer `AGENTS.md` was preserved without
  activating the harness; marked-block merge, refresh, and backup were added.

## Skipped Proof

- `shellcheck`: unavailable in the current environment.
- Real coding-agent benchmark tasks: require representative consumer repositories
  and repeated runs after this repository contract is adopted.

## Residual Unproven Behavior

- Detection accuracy outside the current supported stack fixtures.
- Measured effect of Flow v2 on maintainability and escaped defects over time.

## Parent Integration Evidence

- Not applicable; TSK-001 is one durable task rather than a decomposed parent.
