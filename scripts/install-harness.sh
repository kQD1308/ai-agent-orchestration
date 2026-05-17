#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/install-harness.sh --target /path/to/repo [--dry-run] [--force] [--skip-existing]

Options:
  --target <path>    Target repository path
  --dry-run          Show what would be copied without writing files
  --force            Overwrite existing files in the target
  --skip-existing    Skip files that already exist in the target
  --help             Show this help message

Notes:
  - Default behavior is safe: existing files are skipped unless --force is used.
  - The script installs AGENTS.md and the .harness/ directory.
EOF
}

TARGET=""
DRY_RUN=0
FORCE=0
SKIP_EXISTING=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET="${2:-}"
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
  usage >&2
  exit 1
fi

if [[ ! -d "$TARGET" ]]; then
  echo "Target directory does not exist: $TARGET" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [[ "$TARGET" == "$SOURCE_ROOT" ]]; then
  echo "Target cannot be the harness source repository itself." >&2
  exit 1
fi

if ! command -v rsync >/dev/null 2>&1; then
  echo "rsync is required but was not found." >&2
  exit 1
fi

RSYNC_OPTS=(-a --itemize-changes)

if [[ "$DRY_RUN" -eq 1 ]]; then
  RSYNC_OPTS+=(--dry-run)
fi

if [[ "$FORCE" -eq 1 && "$SKIP_EXISTING" -eq 1 ]]; then
  echo "--force and --skip-existing cannot be used together." >&2
  exit 1
fi

if [[ "$FORCE" -eq 0 ]]; then
  RSYNC_OPTS+=(--ignore-existing)
fi

echo "Installing harness into: $TARGET"
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "Mode: dry-run"
elif [[ "$FORCE" -eq 1 ]]; then
  echo "Mode: overwrite existing files"
else
  echo "Mode: skip existing files"
fi

mkdir -p "$TARGET/.harness"

rsync "${RSYNC_OPTS[@]}" "$SOURCE_ROOT/AGENTS.md" "$TARGET/AGENTS.md"
rsync "${RSYNC_OPTS[@]}" "$SOURCE_ROOT/.harness/" "$TARGET/.harness/"

echo "Install complete."
