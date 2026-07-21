#!/usr/bin/env bash

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
detector="$root/scripts/detect-skills.sh"
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT

assert_names() {
  local target=$1
  local expected=$2
  local actual
  actual="$($detector --target "$target" --names-only | LC_ALL=C sort | tr '\n' ' ' | sed 's/ $//')"
  [[ "$actual" == "$expected" ]] || {
    echo "routing mismatch for $target: expected '$expected', got '$actual'" >&2
    exit 1
  }
}

mkdir -p "$temp/unknown"
printf '{"dependencies":{"express":"latest"}}\n' >"$temp/unknown/package.json"
assert_names "$temp/unknown" ''

mkdir -p "$temp/django"
printf 'Django==5.2\ndjangorestframework==3.16\n' >"$temp/django/requirements.txt"
touch "$temp/django/manage.py"
assert_names "$temp/django" 'backend-drf'

mkdir -p "$temp/react"
printf '{"dependencies":{"react":"latest","react-dom":"latest"}}\n' >"$temp/react/package.json"
assert_names "$temp/react" 'frontend-react'

mkdir -p "$temp/mobile"
printf '{"dependencies":{"expo":"latest","react-native":"latest"}}\n' >"$temp/mobile/package.json"
assert_names "$temp/mobile" 'mobile-react-native'

mkdir -p "$temp/infra/.github/workflows"
printf 'name: CI\n' >"$temp/infra/.github/workflows/ci.yml"
assert_names "$temp/infra" 'devops-k8s'

mkdir -p "$temp/monorepo/apps/api" "$temp/monorepo/apps/web" "$temp/monorepo/deploy"
touch "$temp/monorepo/apps/api/manage.py"
printf '{"dependencies":{"next":"latest"}}\n' >"$temp/monorepo/apps/web/package.json"
touch "$temp/monorepo/deploy/Dockerfile"
assert_names "$temp/monorepo" 'backend-drf devops-k8s frontend-react'

evidence="$($detector --target "$temp/monorepo")"
grep -Fq 'backend-drf|high|apps/api/manage.py' <<<"$evidence"
grep -Fq 'frontend-react|high|apps/web/package.json' <<<"$evidence"
grep -Fq 'devops-k8s|high|deploy/Dockerfile' <<<"$evidence"

echo "skill routing fixtures passed"
