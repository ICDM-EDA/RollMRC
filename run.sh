#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ "$(uname -s)" == "Darwin" ]]; then
  exec "$DIR/cli/macos/run.sh" "$@"
else
  exec "$DIR/cli/linux/run.sh" "$@"
fi
