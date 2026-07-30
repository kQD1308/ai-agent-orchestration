#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  scripts/install-harness.sh --target PATH [options]

Options:
  --profile core|detected|full
                      Payload profile. Default: detected.
  --dry-run           Show intended changes without writing files.
  --force             Back up and refresh harness-owned files and AGENTS block.
  --skip-existing     Keep existing files. This is the default.
  --help              Show this help.

Profiles:
  core      Compact workflow, templates, execution/review, overview, and brainstorming skills.
  detected  Core plus high-confidence stack skills detected in the target.
  full      Core plus all bundled stack and explicit workflow skills.

Task history, decisions from the source repository, and local runtime state are
never copied into a consumer repository.
EOF
}

TARGET=""
PROFILE="detected"
DRY_RUN=0
FORCE=0
SKIP_EXISTING=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target|--directory)
      [[ $# -ge 2 ]] || {
        echo "$1 requires a path" >&2
        exit 1
      }
      TARGET="${2:-}"
      shift 2
      ;;
    --profile)
      [[ $# -ge 2 ]] || {
        echo "--profile requires a value" >&2
        exit 1
      }
      PROFILE="${2:-}"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --skip-existing)
      SKIP_EXISTING=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  echo "--target is required" >&2
  exit 1
fi
if [[ ! -d "$TARGET" ]]; then
  echo "Target directory does not exist: $TARGET" >&2
  exit 1
fi
case "$PROFILE" in
  core|detected|full) ;;
  *)
    echo "Unsupported profile: $PROFILE" >&2
    exit 1
    ;;
esac
if [[ "$FORCE" -eq 1 && "$SKIP_EXISTING" -eq 1 ]]; then
  echo "--force and --skip-existing cannot be used together" >&2
  exit 1
fi
if ! command -v rsync >/dev/null 2>&1; then
  echo "rsync is required but was not found" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET="$(cd "$TARGET" && pwd)"

if [[ "$TARGET" == "$SOURCE_ROOT" ]]; then
  echo "Target cannot be the harness source repository itself" >&2
  exit 1
fi

BACKUP_ROOT=""
RSYNC_OPTIONS=(-a --itemize-changes)
if [[ "$DRY_RUN" -eq 1 ]]; then
  RSYNC_OPTIONS+=(--dry-run)
elif [[ "$FORCE" -eq 0 ]]; then
  RSYNC_OPTIONS+=(--ignore-existing)
fi

backup_existing() {
  local relative=$1
  local destination="$TARGET/$relative"
  [[ "$DRY_RUN" -eq 0 && -e "$destination" ]] || return 0
  if [[ -z "$BACKUP_ROOT" ]]; then
    mkdir -p "$TARGET/.harness-backup"
    BACKUP_ROOT="$(mktemp -d "$TARGET/.harness-backup/install.XXXXXX")"
  fi
  mkdir -p "$BACKUP_ROOT/$(dirname "$relative")"
  cp -a "$destination" "$BACKUP_ROOT/$relative"
}

install_path() {
  local relative=$1
  local source="$SOURCE_ROOT/$relative"
  local destination="$TARGET/$relative"
  [[ -e "$source" ]] || {
    echo "Harness source is missing: $relative" >&2
    exit 1
  }
  if [[ "$FORCE" -eq 1 ]]; then
    backup_existing "$relative"
  fi
  if [[ "$DRY_RUN" -eq 0 ]]; then
    mkdir -p "$(dirname "$destination")"
  fi
  if [[ -d "$source" ]]; then
    rsync "${RSYNC_OPTIONS[@]}" "$source/" "$destination/"
  else
    rsync "${RSYNC_OPTIONS[@]}" "$source" "$destination"
  fi
}

install_skill() {
  local skill=$1
  local relative=".agents/skills/$skill"
  local source="$SOURCE_ROOT/$relative"
  local destination="$TARGET/$relative"

  [[ -e "$source" ]] || {
    echo "Harness skill source is missing: $relative" >&2
    exit 1
  }
  if [[ -e "$destination" && "$FORCE" -eq 0 ]]; then
    echo "Keeping existing Codex skill: $relative"
    return 0
  fi
  if [[ -e "$destination" && "$FORCE" -eq 1 ]]; then
    backup_existing "$relative"
    if [[ "$DRY_RUN" -eq 0 ]]; then
      rm -rf "$destination"
    fi
  fi
  install_path "$relative"
}

install_reviewer_config() {
  local relative='.harness/reviewers.json'
  local destination="$TARGET/$relative"

  if [[ -e "$destination" ]]; then
    echo "Keeping consumer reviewer config: $relative"
    return 0
  fi
  install_path "$relative"
}

remove_legacy_skill_payload() {
  local relative='.harness/skills'
  local destination="$TARGET/$relative"
  [[ -e "$destination" && "$FORCE" -eq 1 ]] || return 0

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "Would remove legacy skill payload: $destination"
    return 0
  fi
  backup_existing "$relative"
  rm -rf "$destination"
}

install_agent_entrypoint() {
  local source="$SOURCE_ROOT/AGENTS.md"
  local destination="$TARGET/AGENTS.md"
  local begin='<!-- HARNESS:BEGIN -->'
  local end='<!-- HARNESS:END -->'
  local begin_count=0
  local end_count=0

  grep -Fq "$begin" "$source" && grep -Fq "$end" "$source" || {
    echo "Source AGENTS.md lacks canonical Harness markers" >&2
    exit 1
  }

  if [[ ! -e "$destination" ]]; then
    install_path AGENTS.md
    return 0
  fi

  begin_count="$(grep -Fxc "$begin" "$destination" || true)"
  end_count="$(grep -Fxc "$end" "$destination" || true)"
  if [[ "$begin_count" -ne "$end_count" || "$begin_count" -gt 1 ]]; then
    echo "Target AGENTS.md has malformed Harness markers" >&2
    exit 1
  fi

  if [[ "$begin_count" -eq 1 && "$FORCE" -eq 0 ]]; then
    echo "Keeping existing Harness block in AGENTS.md"
    return 0
  fi
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "Would update Harness block in $destination"
    return 0
  fi

  backup_existing AGENTS.md
  local temporary
  temporary="$(mktemp "$TARGET/.agents.XXXXXX")"
  if [[ "$begin_count" -eq 0 ]]; then
    cat "$destination" >"$temporary"
    printf '\n' >>"$temporary"
    awk -v begin="$begin" -v end="$end" '
      $0 == begin {copy=1}
      copy {print}
      $0 == end {exit}
    ' "$source" >>"$temporary"
  else
    awk -v marker="$begin" '$0 == marker {exit} {print}' "$destination" >"$temporary"
    awk -v begin="$begin" -v end="$end" '
      $0 == begin {copy=1}
      copy {print}
      $0 == end {exit}
    ' "$source" >>"$temporary"
    awk -v marker="$end" 'seen {print} $0 == marker {seen=1}' "$destination" >>"$temporary"
  fi
  mv "$temporary" "$destination"
}

install_ignore_rules() {
  local ignore="$TARGET/.gitignore"
  local rules=(
    '.harness/runtime/'
    '.harness/cache/'
    '.harness/tmp/'
    '.harness/logs/'
    '.harness/sessions/'
    '.harness/evidence/local/'
    '.harness/test-output/'
    '.harness/*.db'
  )
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "Would ensure harness local-state rules in $ignore"
    return 0
  fi
  touch "$ignore"
  local rule
  for rule in "${rules[@]}"; do
    grep -Fqx "$rule" "$ignore" || printf '%s\n' "$rule" >>"$ignore"
  done
}

core_paths=(
  .harness/README.md
  .harness/docs
  .harness/templates
)

core_skills=(engineering-execution code-review project-overview brainstorming)
specialized_skills=(backend-drf frontend-react mobile-react-native devops-k8s)
workflow_skills=(commit-code create-pr captain-lead-orchestration captain-fleet-orchestration antigravity-code-review cross-code-review)

echo "Installing harness profile '$PROFILE' into: $TARGET"
install_agent_entrypoint
for path in "${core_paths[@]}"; do
  install_path "$path"
done

selected_skills=("${core_skills[@]}")
if [[ "$PROFILE" == "detected" ]]; then
  while IFS= read -r skill; do
    if [[ -n "$skill" ]]; then
      selected_skills+=("$skill")
    fi
  done < <("$SCRIPT_DIR/detect-skills.sh" --target "$TARGET" --names-only)
elif [[ "$PROFILE" == "full" ]]; then
  selected_skills+=("${specialized_skills[@]}" "${workflow_skills[@]}")
  install_reviewer_config
fi

for skill in "${selected_skills[@]}"; do
  install_skill "$skill"
done
remove_legacy_skill_payload

if [[ "$DRY_RUN" -eq 0 ]]; then
  mkdir -p "$TARGET/.harness/tasks" "$TARGET/.harness/decisions"
fi
install_ignore_rules

if [[ "$DRY_RUN" -eq 0 && -n "$BACKUP_ROOT" && -d "$BACKUP_ROOT" ]]; then
  echo "Backup: $BACKUP_ROOT"
fi
printf 'Selected skills:'
printf ' %s' "${selected_skills[@]}"
printf '\n'
echo 'Project orientation: invoke $project-overview; request persistence to adopt .harness/project-map.md'
echo "Install complete"
