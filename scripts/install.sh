#!/usr/bin/env bash

set -Eeuo pipefail

readonly REPOSITORY="kQD1308/ai-agent-orchestration"
readonly REF="main"

usage() {
  cat <<'EOF'
Install the Harness from GitHub.

Usage:
  curl -fsSL "https://raw.githubusercontent.com/kQD1308/ai-agent-orchestration/main/scripts/install.sh?$(date +%s)" | bash
  curl -fsSL "https://raw.githubusercontent.com/kQD1308/ai-agent-orchestration/main/scripts/install.sh?$(date +%s)" | bash -s -- [installer options]

Without --target, the current working directory is used. Installer options
such as --profile, --dry-run, and --force are passed through unchanged.
EOF
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
fi

for command_name in curl mktemp rsync tar; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "Required command not found: $command_name" >&2
    exit 1
  fi
done

installer_args=("$@")
has_target=0
for argument in "$@"; do
  case "$argument" in
    --target|--directory)
      has_target=1
      break
      ;;
  esac
done

if [[ "$has_target" -eq 0 ]]; then
  installer_args=(--target "$PWD" "${installer_args[@]}")
fi

temporary_root="$(mktemp -d "${TMPDIR:-/tmp}/harness-install.XXXXXX")"
cleanup() {
  rm -rf "$temporary_root"
}
trap cleanup EXIT

archive="$temporary_root/harness.tar.gz"
source_root="$temporary_root/source"
archive_url="https://github.com/$REPOSITORY/archive/refs/heads/$REF.tar.gz"

echo "Downloading Harness from $REPOSITORY@$REF..."
curl \
  --fail \
  --silent \
  --show-error \
  --location \
  --retry 3 \
  --connect-timeout 10 \
  --proto '=https' \
  --tlsv1.2 \
  --output "$archive" \
  "$archive_url"

mkdir -p "$source_root"
tar --extract --gzip --file "$archive" --directory "$source_root" --strip-components=1

installer="$source_root/scripts/install-harness.sh"
if [[ ! -f "$installer" ]]; then
  echo "Downloaded archive does not contain scripts/install-harness.sh" >&2
  exit 1
fi

bash "$installer" "${installer_args[@]}"
