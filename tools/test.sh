#!/bin/bash
# Runs the headless test suite in a throwaway Godot project.
# Usage: GODOT=/path/to/Godot tools/test.sh
# Optional: EXTRA_MODS / EXTRA_TESTS, space-separated absolute paths.
set -euo pipefail
cd "$(dirname "$0")/.."
# Untracked tools/local.env may set GODOT=/path/to/Godot for this machine.
[ -f tools/local.env ] && . tools/local.env
GODOT="${GODOT:-$(command -v godot || true)}"
[ -x "$GODOT" ] || { echo "Godot binary not found, set GODOT=..."; exit 2; }

WORK="$(mktemp -d "${TMPDIR:-/tmp}/sw-tests.XXXXXX")"
[ -n "${KEEP:-}" ] || trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/mods"
cp -R mods/sw_core mods/sw_devtools mods/sw_units mods/sw_world "$WORK/mods/"
cp -R tests "$WORK/"
# Other repos (e.g. the private research repo) add their mods and tests here.
for d in ${EXTRA_MODS:-}; do cp -R "$d" "$WORK/mods/"; done
for d in ${EXTRA_TESTS:-}; do cp -R "$d"/. "$WORK/tests/"; done
cp "$GODOT" "$WORK/Godot"
touch "$WORK/_sc_"
mkdir -p "$WORK/.godot"
echo "list=[]" > "$WORK/.godot/global_script_class_cache.cfg"
cat > "$WORK/project.godot" <<'CFG'
config_version=5
[application]
config/name="SwTests"
run/main_scene="res://runner.tscn"
CFG
cat > "$WORK/runner.tscn" <<'SCN'
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://tests/runner.gd" id="1"]
[node name="Runner" type="Node"]
script = ExtResource("1")
SCN

cd "$WORK"
set +e
HOME="$WORK" ./Godot --headless --log-file "$WORK/test.log" --quit-after 600 >"$WORK/stdout.log" 2>&1
code=$?
set -e
grep -E "^(FAIL|RESULT)|SCRIPT ERROR|Parse Error|ERROR:" "$WORK/stdout.log" || true
# Godot aborts only the failing test function on a runtime error, so the runner would count it as passed.
grep -q "SCRIPT ERROR" "$WORK/stdout.log" && { echo "runtime error in a test, see above"; exit 1; }
grep -q "^RESULT" "$WORK/stdout.log" || { echo "runner did not finish, last: $(grep "^RUN" "$WORK/stdout.log" | tail -1)"; tail -5 "$WORK/stdout.log"; exit 1; }
exit $code
