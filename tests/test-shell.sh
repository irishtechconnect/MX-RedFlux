#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
bash -n "$ROOT/bin/mx-redflux"
bash -n "$ROOT/install.sh"
bash -n "$ROOT/uninstall.sh"
echo "Shell syntax checks passed."
"$ROOT/bin/mx-redflux" --help >/dev/null
if "$ROOT/bin/mx-redflux" definitely-not-a-preset >/dev/null 2>&1; then
  echo "Invalid preset unexpectedly succeeded." >&2
  exit 1
fi
echo "CLI smoke tests passed."
