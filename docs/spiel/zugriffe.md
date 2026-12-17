# Spielzugriffe der Demo-Mods

Bestandsaufnahme aller Zugriffe von `stormtrooper_helmet`, `welt_theme` und `lambda_wreck_building` (ohne `dev/`) auf das Spiel, abgeglichen mit dem API-Dump von EA 0.1.240. Grundlage für `mods/sw_core/game_adapter.gd`.

## `game.gd`-Eigenschaften

| Eigenschaft | Nutzung | EA |
| --- | --- | --- |
| `arena` (auch Node `Arena`) | Weltwurzel, Kollisionsboxen, Gebäude | ja |
| `map` | Kartentyp und Deckungsabfragen | ja |
| `command` | Befehlsstand, Auswahl | ja |
| `vehicles`, `soldiers`, `squads` | Einheitenlisten | ja |
| `cover` | Deckungssystem (`cover_system.gd`) | ja |
| `supply` | Versorgungsnetz (`supply_net.gd`) | ja |
| `trench` | Grabensystem | ja |
| `player_team`, `player_force` | Spielerseite | ja |
| `camera` | Kamera | ja |
| `_tracers`, `_tracer_*` | Leuchtspur-Optik (privat, bricht leicht) | ja |

## Methoden

| Methode | Ort | EA |
| --- | --- | --- |
| `spawn_rts_infantry(team, at, kind)` | `game.gd` | ja |
| `spawn_rts_vehicle(team, at, want, factory)` | `game.gd` | ja |
| `crush_terrain`, `_renav(region)` | `game.gd` | ja |
| `add_box`, `remove_box`, `box_aabb`, `box_indices_in`, `spawn_building`, `building_fits` | `arena.gd` | ja |
| `add_static`, `remove_static`, `rebuild_boxes` | `cover_system.gd` | ja |
| `covers` | `tactical_map.gd`, `tunnel_map.gd` | ja |
| `credit` | `supply_net.gd` | ja |
| `spawn_point` | `facility.gd` | ja |
| `_ground_under_mouse` | Demo: `command.gd` | **fehlt**, Ersatz über Kamera-Raycast |

## Events (DefiladeSE 1.1.3)

`tick`, `node_added`, `node_removed`, `match_started`, `match_ended`, `setting_changed`.

## Folgerungen

- Fast alle Zugriffe überleben den Wechsel auf EA. Neu in EA: `spawn_jet(team, at, seed)`.
- Private Namen (`_renav`, `_tracers`) laufen nur über den Adapter und werden bei jedem Update zuerst geprüft.
- Die Demo griff an rund 80 Stellen direkt per `get("…")`, `call("…")` und Node-Pfad zu. Im neuen Code steht jeder Name genau einmal im Adapter.
