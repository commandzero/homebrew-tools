#!/usr/bin/env bash
# Preserve the original entry point for callers of the multi-host builder.
set -euo pipefail
exec "$(dirname -- "$0")/bottles-build.sh" "$@"
