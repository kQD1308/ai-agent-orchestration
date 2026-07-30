#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  fingerprint-target.sh --repository PATH --base REF [--head WORKING_TREE|REF]

Print the canonical git-review-target-v1 fingerprint for a working tree or
commit range. The command is read-only and includes tracked changes plus
untracked file paths, Git modes, and contents for WORKING_TREE targets.
Dirty initialized submodules are rejected because their nested worktree state
cannot be represented canonically by the parent repository diff.
EOF
}

reject_dirty_submodules() {
  local dirty_submodules

  if ! dirty_submodules="$(
    # Expand submodule variables in the foreach shell, not in this parent shell.
    # shellcheck disable=SC2016
    git -C "$REPOSITORY_ROOT" submodule foreach --quiet --recursive '
      submodule_status="$(
        git -c core.fsmonitor=false status \
          --porcelain=v1 --untracked-files=all --ignore-submodules=none
      )" || exit 1
      if test -n "$submodule_status"; then
        printf "%s\n" "$displaypath"
      fi
    '
  )"; then
    echo "Unable to inspect submodule state" >&2
    exit 1
  fi

  [[ -z "$dirty_submodules" ]] || {
    echo "Dirty submodules are not supported for WORKING_TREE fingerprints:" >&2
    printf '%s\n' "$dirty_submodules" >&2
    exit 1
  }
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
  reject_dirty_submodules
else
  HEAD_MARKER="$(git -C "$REPOSITORY_ROOT" rev-parse --verify "${HEAD_TARGET}^{commit}")"
fi

(
  cd "$REPOSITORY_ROOT"
  {
    printf 'git-review-target-v1\0base\0%s\0head\0%s\0' "$BASE_SHA" "$HEAD_MARKER"
    if [[ "$HEAD_MARKER" == "WORKING_TREE" ]]; then
      git -c core.filemode=true diff \
        --no-ext-diff --no-textconv --binary --full-index "$BASE_SHA" --
      while IFS= read -r -d '' file_name; do
        file_mode="100644"
        if [[ -L "$file_name" ]]; then
          file_mode="120000"
        elif [[ -x "$file_name" ]]; then
          file_mode="100755"
        fi
        if [[ "$file_mode" == "120000" ]]; then
          file_hash="$(readlink -n "./$file_name" | git hash-object --stdin)"
        else
          file_hash="$(git hash-object --no-filters -- "$file_name")"
        fi
        printf 'untracked\0%s\0%s\0%s\0' \
          "$file_name" "$file_mode" "$file_hash"
      done < <(git ls-files --others --exclude-standard -z | LC_ALL=C sort -z)
    else
      git diff --no-ext-diff --no-textconv --binary --full-index \
        "$BASE_SHA" "$HEAD_MARKER" --
    fi
  } | git hash-object --stdin
)
