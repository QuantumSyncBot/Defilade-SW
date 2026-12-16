#!/bin/bash
# Formatting and lint checks for all GDScript in mods/ and tests/.
# Usage: tools/lint.sh [--fix]   (--fix rewrites files with gdformat)
set -euo pipefail
cd "$(dirname "$0")/.."
BIN="tools/.venv/bin"
if [ ! -x "$BIN/gdlint" ]; then
  python3 -m venv tools/.venv && "$BIN/pip" install -q -r tools/requirements-dev.txt
fi
files=$(find mods tests -name '*.gd' 2>/dev/null || true)
[ -z "$files" ] && { echo "no GDScript files yet"; exit 0; }
if [ "${1:-}" = "--fix" ]; then
  "$BIN/gdformat" $files
else
  "$BIN/gdformat" --check $files
fi
"$BIN/gdlint" $files
