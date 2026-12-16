# 0002 · Projektstruktur (16.12.2026)

**Entscheidung:** Das Repo liegt in `~/Development/Defilade-SW`. Es gibt fünf Mods (`sw_core`, `sw_units`, `sw_buildings`, `sw_world`, `sw_devtools`), einen Spiel-Adapter und ein zentrales Rückbau-Register. Die Mods sind per Symlink im Spiel eingebunden.

**Warum:** In der Demo hatten `welt_theme/main.gd` 3597 und `stormtrooper_helmet/main.gd` 2675 Zeilen. Platzieren war fünfmal getrennt gebaut, Rückbau elfmal von Hand, und über 30 `.bak`-Dateien lagen in den Mods. Ein gemeinsamer Katalog oder eine Liste verworfener Ansätze fehlte, deshalb wurde doppelt gebaut und sich im Kreis gedreht.

**Verworfen:** ein 1:1-Port der Demo-Mods, weil die Probleme dann mitwandern, und ein kompletter Neuschrieb, weil gelöste Fehler sich dann wiederholen.
