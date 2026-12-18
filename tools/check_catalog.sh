#!/bin/bash
# Fails if a library file, feature or dev tool is missing from docs/katalog.md,
# so undocumented work shows up in CI instead of being found by accident.
set -euo pipefail
cd "$(dirname "$0")/.."
missing=0
shopt -s nullglob
for path in mods/sw_core/*.gd mods/*/features/*/ mods/sw_devtools/probes/*.gd mods/sw_devtools/tools/*.gd; do
  entry="${path#mods/}"
  entry="${entry%/}"
  if ! grep -qF "$entry" docs/katalog.md; then
    echo "missing in docs/katalog.md: $entry"
    missing=1
  fi
done
exit $missing
