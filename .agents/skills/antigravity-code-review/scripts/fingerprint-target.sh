#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  fingerprint-target.sh --repository PATH --base REF [--head WORKING_TREE|REF]

Print the canonical git-review-target-v1 fingerprint for a working tree or
commit range. The command is read-only and includes tracked changes plus
untracked file paths, Git modes, and contents for WORKING_TREE targets.
EOF
}

REPOSITORY=""
BASE=""
HEAD_TARGET="WORKING_TREE"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repository)
      [[ $# -ge 2 ]] || {
        echo "--repository requires a path" >&2
        exit 1
      }
      REPOSITORY="${2:-}"
      shift 2
      ;;
    --base)
      [[ $# -ge 2 ]] || {
        echo "--base requires a ref" >&2
        exit 1
      }
      BASE="${2:-}"
      shift 2
      ;;
    --head)
      [[ $# -ge 2 ]] || {
        echo "--head requires WORKING_TREE or a ref" >&2
        exit 1
      }
      HEAD_TARGET="${2:-}"
      shift 2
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

[[ -n "$REPOSITORY" ]] || {
  echo "--repository is required" >&2
  exit 1
}
[[ -n "$BASE" ]] || {
  echo "--base is required" >&2
  exit 1
}
[[ -d "$REPOSITORY" ]] || {
  echo "Repository directory does not exist: $REPOSITORY" >&2
  exit 1
}

REPOSITORY="$(cd "$REPOSITORY" && pwd -P)"
REPOSITORY_ROOT="$(git -C "$REPOSITORY" rev-parse --show-toplevel)"
REPOSITORY_ROOT="$(cd "$REPOSITORY_ROOT" && pwd -P)"
[[ "$REPOSITORY" == "$REPOSITORY_ROOT" ]] || {
  echo "--repository must be the repository root: $REPOSITORY_ROOT" >&2
  exit 1
}

BASE_SHA="$(git -C "$REPOSITORY_ROOT" rev-parse --verify "${BASE}^{commit}")"
if [[ "$HEAD_TARGET" == "WORKING_TREE" ]]; then
  HEAD_MARKER="WORKING_TREE"
else
  HEAD_MARKER="$(git -C "$REPOSITORY_ROOT" rev-parse --verify "${HEAD_TARGET}^{commit}")"
fi

(
  cd "$REPOSITORY_ROOT"
  {
    printf 'git-review-target-v1\0base\0%s\0head\0%s\0' "$BASE_SHA" "$HEAD_MARKER"
    if [[ "$HEAD_MARKER" == "WORKING_TREE" ]]; then
      git -c core.filemode=true diff --binary --full-index "$BASE_SHA" --
      while IFS= read -r -d '' file_name; do
        file_mode="100644"
        if [[ -L "$file_name" ]]; then
          file_mode="120000"
        elif [[ -x "$file_name" ]]; then
          file_mode="100755"
        fi
        if [[ "$file_mode" == "120000" ]]; then
          file_hash="$(readlink -n "$file_name" | git hash-object --stdin)"
        else
          file_hash="$(git hash-object --no-filters -- "$file_name")"
        fi
        printf 'untracked\0%s\0%s\0%s\0' \
          "$file_name" "$file_mode" "$file_hash"
      done < <(git ls-files --others --exclude-standard -z | LC_ALL=C sort -z)
    else
      git diff --binary --full-index "$BASE_SHA" "$HEAD_MARKER" --
    fi
  } | git hash-object --stdin
)
