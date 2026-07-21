#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scripts/detect-skills.sh [--target PATH] [--names-only]

Detect high-confidence supported stack skills from repository evidence.
No output means the core skills should be used without a framework guess.
EOF
}

TARGET="."
NAMES_ONLY=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      [[ $# -ge 2 ]] || {
        echo "--target requires a path" >&2
        exit 1
      }
      TARGET="${2:-}"
      shift 2
      ;;
    --names-only)
      NAMES_ONLY=1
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

if [[ ! -d "$TARGET" ]]; then
  echo "Target directory does not exist: $TARGET" >&2
  exit 1
fi

TARGET="$(cd "$TARGET" && pwd)"

find_manifest_match() {
  local pattern=$1
  shift
  find "$TARGET" \
    \( -name .git -o -name node_modules -o -name vendor -o -name .venv -o -name dist -o -name build \) -prune -o \
    -type f \( "$@" \) -exec grep -EIl -- "$pattern" {} + 2>/dev/null |
    LC_ALL=C sort | head -n 1 || true
}

relative() {
  local path=$1
  printf '%s\n' "${path#"$TARGET"/}"
}

emit() {
  local skill=$1
  local evidence=$2
  if [[ "$NAMES_ONLY" -eq 1 ]]; then
    printf '%s\n' "$skill"
  else
    printf '%s|high|%s\n' "$skill" "$evidence"
  fi
}

django_evidence="$({
  find "$TARGET" \
    \( -name .git -o -name .venv -o -name node_modules \) -prune -o \
    -type f -name manage.py -print | LC_ALL=C sort | head -n 1
} || true)"
if [[ -z "$django_evidence" ]]; then
  django_evidence="$(find_manifest_match \
    '(^|[^[:alnum:]_-])(django|djangorestframework)([^[:alnum:]_-]|$)' \
    -name pyproject.toml -o -name 'requirements*.txt' -o -name Pipfile -o -name poetry.lock)"
fi
if [[ -n "$django_evidence" ]]; then
  emit backend-drf "$(relative "$django_evidence")"
fi

react_evidence="$(find_manifest_match \
  '"(react-dom|next|@vitejs/plugin-react)"[[:space:]]*:' \
  -name package.json)"
if [[ -n "$react_evidence" ]]; then
  emit frontend-react "$(relative "$react_evidence")"
fi

mobile_evidence="$(find_manifest_match \
  '"(expo|react-native)"[[:space:]]*:' \
  -name package.json)"
if [[ -n "$mobile_evidence" ]]; then
  emit mobile-react-native "$(relative "$mobile_evidence")"
fi

infra_evidence="$({
  find "$TARGET" \
    \( -name .git -o -name node_modules -o -name vendor -o -name .venv \) -prune -o \
    -type f \( -name 'Dockerfile*' -o -name 'Chart.yaml' -o -path '*/.github/workflows/*.yml' \
    -o -path '*/.github/workflows/*.yaml' -o -path '*/k8s/*.yml' -o -path '*/k8s/*.yaml' \
    -o -path '*/kubernetes/*.yml' -o -path '*/kubernetes/*.yaml' -o -path '*/helm/*' \) \
    -print | LC_ALL=C sort | head -n 1
} || true)"
if [[ -n "$infra_evidence" ]]; then
  emit devops-k8s "$(relative "$infra_evidence")"
fi
