#!/bin/bash
# Verlinkt jeden Mod mit mod.json aus mods/ in den Mod-Ordner des Spiels.
# --check: prüft nur, ob die DefiladeSE-dylib noch eingesetzt ist (nach Steam-Updates).
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
GAME_MODS="$HOME/Library/Application Support/Godot/app_userdata/Defilade/mods"
FW="$HOME/Library/Application Support/Steam/steamapps/common/Defilade/Defilade.app/Contents/Frameworks"
if [ -f "$FW/libsentry_orig.macos.release.dylib" ]; then echo "DefiladeSE-dylib: eingesetzt"
else echo "DefiladeSE-dylib: FEHLT (Steam-Update?) – siehe docs/handbuch/mac-integration.md"; fi
ACF="$HOME/Library/Application Support/Steam/steamapps/appmanifest_5246700.acf"
[ -f "$ACF" ] && echo "Steam-Build: $(awk -F'"' '/"buildid"/{print $4}' "$ACF")"
[ "${1:-}" = "--check" ] && exit 0
mkdir -p "$GAME_MODS"
for mod in "$REPO"/mods/*/; do
  name="$(basename "$mod")"
  [ -f "$mod/mod.json" ] || { echo "übersprungen: $name (noch kein mod.json)"; continue; }
  target="$GAME_MODS/$name"
  if [ -e "$target" ] && [ ! -L "$target" ]; then echo "WARNUNG: $target ist ein echter Ordner, nicht verändert"; continue; fi
  ln -sfn "${mod%/}" "$target"; echo "verlinkt: $name"
done
