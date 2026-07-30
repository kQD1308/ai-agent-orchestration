#!/usr/bin/env bash

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

while IFS= read -r script; do
  bash -n "$script"
done < <(find scripts tests -type f -name '*.sh' | LC_ALL=C sort)

tests/test-harness-contract.sh
tests/test-skill-routing.sh
tests/test-install-harness.sh
tests/test-install-harness-powershell.sh

git diff --check

echo "harness validation passed"
