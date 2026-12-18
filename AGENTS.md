# Defilade-SW · Regeln für alle Agenten

Star-Wars-Mod (Imperium = BLUFOR) für **Defilade Early Access** (Steam 5246700, Godot 4.7.1) über **DefiladeSE**. Gilt für Claude Code, Codex, Cowork und alle anderen. Jose: Deutsch, kurze Updates, „nice and dirty“, ehrliche Einschätzungen.

## Erst nachsehen, dann bauen
1. `docs/katalog.md`: Gibt es das Werkzeug oder Asset schon?
2. `docs/entscheidungen/`: Wurde das schon probiert oder verworfen?
3. `docs/handbuch/`: Gibt es bekannte Fallen dazu?
4. `archive/demo/`: Wie war es in der Demo gelöst? Nur lesen und das Beste herauslösen, nicht blind kopieren.

## Wohin mit der Arbeit
- **Sauber und für Spieler:** hier, mit sw_core, Tests und Katalog-Eintrag.
- **Quick and dirty, Testfahrzeuge, Probieren:** nicht hier, sondern in der privaten Werkbank (`PRIVATE_REPO` in `tools/local.env`, eine Zeile pro Experiment in deren README). Was bleiben soll, wird sauber hierher portiert.

## Struktur
| Ordner | Inhalt |
| --- | --- |
| `mods/sw_core/` | Bibliothek: `core` (Fassade), `game_adapter`, `unit_access`, `lifecycle` (Rückbau-Register), `spawn_watch`; geplant `placement`, `ui`, `mesh_utils` |
| `mods/sw_units/`, `sw_buildings/`, `sw_world/` | Spielinhalte, **je Feature ein Unterordner** mit Skript, Modellen und kurzer `README.md` |
| `mods/sw_devtools/` | Probes, Spawns, Messungen, Exporte, Test Range. Geht nie ins Spieler-ZIP. |
| `assets/` | Blender-Quellen und Bake-/Export-Skripte |
| `tools/` | `link.sh`, Packer, Headless-Test, Dump-Diff |
| `docs/spiel/` | API-Dumps je Spielversion, bereinigt von privaten Daten |
| `docs/blueprints/` | Blueprints für Fahrzeuge, Weltobjekte und Gebäude |
| `docs/backlog.md` | offene Arbeit mit Priorität |
| `archive/demo/` | Stand der Demo 0.1.212 (Doku, Code, GPT-Übergabe), nur lesen. **Nur lokal, nicht in Git.** |

**Code von Claude** (Claude Code, Desktop oder CLI). Andere Chats liefern Ideen, Bilder und Recherche, aber keinen Code direkt ins Repo.

## Code-Qualität (öffentliches Repo)
- **Statische Typen überall** (`var x: int`, `func f(a: Node) -> void`). Bei Godot-Parse-Fehlern wegen nicht ableitbarer Typen explizit typisieren.
- **GDScript-Styleguide:** `snake_case` für Funktionen und Variablen, `PascalCase` für Klassen, `CONSTANT_CASE`. Private Helfer mit `_`. Englische Bezeichner und Kommentare, kurz und nur dort, wo das Warum nicht offensichtlich ist.
- **Eine Verantwortung pro Datei und Klasse.** Komposition statt Vererbungsketten. Features bekommen ihre Abhängigkeiten über `_init(api, core)` und greifen nicht selbst global zu.
- **Daten statt Code:** Maße, Profile und Zuordnungen stehen in Konstanten oder Profil-Ressourcen (JSON oder `Resource`), nicht als magische Zahlen im Ablauf. Ein neues Fahrzeug oder Gebäude bekommt ein neues Profil und keine Skriptkopie (siehe Blueprints).
- **Signale und Events statt Polling**, wo das Spiel oder DefiladeSE sie anbietet. Wo Polling nötig ist, gedrosselt und an einer Stelle.
- **Fehler sichtbar machen:** Bei unerwartetem Spielzustand `api.log_warn` mit Kontext statt stiller Rückgabe.
- **Keine toten Pfade:** auskommentierten Code, alte Varianten und Debug-Ausgaben nicht einchecken. Was nicht mehr gebraucht wird, löscht man, Git merkt es sich.
- **Vor dem Commit:** `tools/lint.sh` (gdformat und gdlint, läuft auch in GitHub Actions) und `tools/test.sh` (headless Tests) grün, dann Selbstreview des Diffs: Ist es die einfachste saubere Lösung, gibt es das schon im Katalog?
- **Neuer Code bekommt Tests**, wo er ohne Spiel prüfbar ist (`tests/test_*.gd`, Fakes in `tests/fakes/`).

## Git und Commits
- **Conventional Commits auf Englisch:** `type(scope): summary` im Imperativ, höchstens 72 Zeichen, kein Punkt am Ende.
  - Typen: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`, `build`.
  - Scopes: `core`, `units`, `buildings`, `world`, `devtools`, `docs`, `tools`, `release`.
  - Beispiele: `feat(units): add AT-AT full-size collision profile`, `fix(core): restore hidden meshes on map change`, `docs(handbook): add bake pitfalls`.
- Ein Thema pro Commit. Der Body erklärt bei Bedarf das Warum und den Prüfstand (headless, Engine-Test oder live).
- Arbeit in Branches (`feat/…`, `fix/…`), `main` bleibt lauffähig.
- **Nie einchecken:** Modelle und Texturen (siehe `assets/README.md`), private Daten (Heimatpfade, Steam-Name, Steam-ID, private Chat-Links), Logs und unbereinigte Dumps.

## Regeln
- **Zugriff auf das Spiel nur über `sw_core/game_adapter.gd`.** Kein Feature greift direkt auf Spielknoten oder Spielfunktionen zu. Ändert ein Early-Access-Update etwas, wird nur der Adapter angepasst.
- **Rückbau über `lifecycle`.** Ein Feature meldet, was es ausblendet, ersetzt oder erzeugt. Zurückgesetzt wird zentral beim Entladen und beim Kartenwechsel.
- **In die Bibliothek kommt nur, was zweimal gebraucht wird**, herausgelöst aus dem besten vorhandenen Stück. Neue Werkzeuge leiten sich vom Bestand ab und werden nicht neu erfunden.
- **Höchstens etwa 500 Zeilen pro Datei.** `main.gd` verbindet nur.
- **Git statt Backups.** Keine `.bak`-Dateien und keine Backup-Ordner in `mods/`. Versuche laufen in Branches. Scratch-Dateien gehören nach `work/` (gitignored).
- **Verworfenes notieren:** eine Datei in `docs/entscheidungen/` mit Grund.
- **Gameplay lädt ohne `sw_devtools`.** Testbuttons, freie Spawns und Messungen gehören nur dorthin.
- **Nur Optik, wo nicht anders gefordert.** Kollision, Deckung, Pathfinding und Spiellogik bleiben unverändert.
- **Begehbare Häuser:** Wände nie ausblenden und keine geschlossenen Volumen darüber setzen. Nur Außenhaut und Dach-Deck, gekoppelt an die Sichtbarkeit des Originaldachs.
- **Die Karte ist prozedural.** Erkennung läuft über Geometrie, Material und Shader, nicht über feste Positionen. Erkennung, Maße und Positionierung haben Vorrang vor Design.
- **Stabile IDs:** Mod-, Unit- und Event-Namen werden nicht umbenannt.
- **Asset-Regeln:** Neue Assets bekommen einen Eintrag im Katalog mit Quelle, Lizenz und Dreiecken. Bekannte Star-Wars-Designs werden nicht von Grund auf nachmodelliert, Joses Vorlagen anpassen ist in Ordnung.

## Spiel und Test
- **DefiladeSE** wird nativ geladen: Die eigene Bibliothek ersetzt `Defilade.app/Contents/Frameworks/libsentry.macos.release.dylib`, das Original liegt als `libsentry_orig…` daneben. Nach jedem Steam-Update neu einsetzen (`tools/link.sh --check`). Details in `docs/handbuch/mac-integration.md`.
- **Mods** lädt das Spiel aus `~/Library/Application Support/Godot/app_userdata/Defilade/mods/`. Dort liegen nur Symlinks auf `mods/`, angelegt mit `tools/link.sh`.
- **Steam-Startoption** `--render-thread safe`. Ohne sie läuft der experimentelle Render-Thread, der in der Demo Abstürze verursacht hat.
- **Kein Mod-Reload mitten im Match.** Für jeden Test das Spiel mit Cmd+Q beenden und neu starten. Im Log prüfen, welche Version geladen ist.
- **Logs:** `app_userdata/Defilade/logs/godot.log` und `mods/DefiladeSE/defiladese_runtime.log`.
- **Probes erst nach dem Aufstellen der Truppen messen.** 5 s nach Matchbeginn sind die Einheitenlisten noch leer.
- **Headless-Tests:** `tools/test.sh` baut ein Wegwerf-Projekt mit allen `sw_*`-Mods und `tests/` und führt alle Tests aus. Godot-Pfad über `GODOT=…`, dauerhaft in der ignorierten `tools/local.env` (Zeile `GODOT="/pfad/zu/Godot"`), sonst `godot` aus dem PATH.
- **Inhalts-Mods nutzen `sw_core` so:** `main.gd` enthält nur `_core = api.load_script("../sw_core/core.gd").new(api, self)` und `_core.load_features(FEATURES)` in `_mod_init` sowie `_core.shutdown()` in `_mod_unload`; `"depends": ["sw_core"]` in `mod.json`. Kein `preload` und kein `class_name`, weil DefiladeSE Skripte aus dem Quelltext kompiliert.
- **Ein Feature** ist ein Skript mit `_init(api, core)`. Verwaltung kommt aus dem Kern, nicht selbst bauen: `core.add_switch()` (F9-Schalter mit Rückbau), `core.every()` (gedrosselter Tick), `core.watch_spawns()` (neue Einheiten erst melden, wenn fertig aufgesetzt), `core.create_lifecycle()` (eigener Rückbau).
- Die Optik beurteilt Jose im Spiel. Screenshots genau vergleichen und nichts schönreden.
