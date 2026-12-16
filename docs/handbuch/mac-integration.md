# DefiladeSE auf macOS: technische Übersicht

Stand 16.12.2026, gegen die vorhandenen Dateien geprüft. Code wurde dabei nicht geändert.

## Kernidee

Unter Windows lädt sich DefiladeSE über eine ersetzte `libsentry.windows.release.x86_64.dll` als GDExtension ins Spiel. Das ist „die exe/dll“. Auf dem Mac gibt es diesen Weg nicht.

Die Mac-Lösung braucht weder DLL noch Patch am Binary oder an der `.pck`:

1. Die Steam-App wird nach `~/Applications/Defilade-Mods.app` kopiert. Auf APFS ist das ein Klon mit `cp -c` und kostet kaum Platz.
2. `Defilade.pck` wird nach `Contents/Resources/Base/` verschoben. Godot findet dann neben dem Binary kein Paket mehr und lädt stattdessen das lose `Resources/project.binary` als Projekt.
3. `project.binary` ist eine Kopie der Projekteinstellungen mit drei Änderungen:
   - `application/run/main_scene` zeigt auf `res://mod_start/boot.tscn`.
   - `use_custom_user_dir` ist an, `custom_user_dir_name` lautet `Defilade-Mods`. Profil, Logs und Spielstände liegen damit getrennt vom Original.
   - Die originale Hauptszene steht in `mod_start/original_scene.txt` (`res://scenes/main.tscn`).
4. Beim Start läuft `boot.gd`:
   - Es lädt `Base/Defilade.pck` per `ProjectSettings.load_resource_pack`.
   - Es kompiliert `DefiladeSE.gd` zur Laufzeit als `GDScript` und hängt es als `/root/DefiladeSE` ein. Das ersetzt den GDExtension-Bootstrap unter Windows.
   - Danach wechselt es in die originale Hauptszene.
5. Die `Info.plist` erhält eine eigene Bundle-ID (`local.defilade.modstarter`) und `SteamAppId`/`SteamGameId` in `LSEnvironment`. Steam muss laufen. Danach wird ad hoc signiert (`codesign --sign -`).

Die Einmal-Vorbereitung (`prepare.gd`) läuft headless mit dem Spiel-Binary selbst. Sie liest das Original-`project.binary` aus der `.pck` (Format `ECFG`), schreibt die geänderte Kopie und kopiert früh benötigte Metadaten (`.godot/*cache*`, `extension_list.cfg`, `.gdextension`, Splash) als lose Dateien heraus.

## Zentrale Dateien

| Datei | Rolle |
| --- | --- |
| `defilade-mod-starter-mac/Setup.swift` | Installationslogik: Spiel finden, prüfen, klonen, `prepare` ausführen, Plist, Signatur |
| `defilade-mod-starter-mac/Installer.swift` | Fenster-UI und CLI (`--install --extender … --tickets … [--game] [--target]`) |
| `defilade-mod-starter-mac/prepare.gd` | erzeugt `project.binary` und `original_scene.txt` |
| `defilade-mod-starter-mac/boot.gd` / `boot.tscn` | Laufzeit-Start: Pack laden, DefiladeSE einhängen, Hauptszene starten |
| `defilade-mod-starter-mac/build.sh` | baut den Installer (swiftc, arm64, macOS 13+, Ad-hoc-Signatur, ZIP und SHA256) |
| `work/mod-launcher/Installieren.command` | ältere Python-Fassung desselben Ablaufs. **Damit wurde unsere aktive App gebaut** (siehe `installation.json`). |
| `outputs/Defilade-Mods.app/Contents/Resources/mod_start/` | aktive Laufzeitdateien, `boot.gd` lokal angepasst, Original in `boot.gd.bak_original` |

## Lokale Anpassungen an der aktiven App (nicht im Starter-Repo)

- **Render-Thread-Neustart** in `boot.gd`: Ohne `DEFILADE_SAFE_RT` startet sich die App einmal mit `--render-thread safe` neu. Notbremse ist die Datei `mod_start/no_relaunch`. Grund: Mit dem Standard „Separate“ gab es Abstürze.
- **Mod-Ordner im Bundle**: `boot.gd` nimmt zuerst `Contents/MacOS/mods` und nur ersatzweise `~/Library/Application Support/Defilade-Mods/mods`.
- **`override.cfg`** liegt in `Resources/` und `MacOS/`. Laut Notizen ignoriert das Spiel ihn, er ist wirkungslos.
- **DefiladeSE 1.1.1** statt 1.1.0: eigene kleine Erweiterung, `register_quick_button(..., show_in_dock)` und rund 89 Zeilen in `ModMenu.gd`. Muss bei einem DefiladeSE-Update erneut eingepflegt oder ersetzt werden.
- Die Starter-Repo-Fassung hat dafür sauberere Updates mit Hash-Quittung `starter-seed.cfg` und verschiebt den Mod-Ordner nach vorn für „Open mods folder“.

## Pfade und Kennungen

| | Demo | Early Access |
| --- | --- | --- |
| Steam-Ordner | `steamapps/common/Defilade Demo/Defilade.app` | `steamapps/common/Defilade/Defilade.app` |
| Steam-App-ID | 5592220 | 5246700 |
| Bundle-ID | `com.rbgames.defilade.demo` | `com.rbgames.defilade` |
| Version / Build | 0.1.212 / 27136715 | 0.1.240 / 27420905 |
| Engine | Godot 4.7.1.stable.defilade_mt5 | gleich |
| `.pck` | 3,96 GB, eigener Header | 5,93 GB, **identischer Header** |

Profil der Demo-Mods: `~/Library/Application Support/Defilade-Mods/` mit `mods/`, `logs/`, DefiladeSE-Runtime-Log und Einstellungen.

## Was für Early Access anzupassen ist

Engine, Paketformat und App-Aufbau sind gleich. Der Ansatz sollte deshalb unverändert funktionieren. Fest verdrahtet und anzupassen sind:

1. `Setup.swift`: Bundle-ID-Prüfung `com.rbgames.defilade.demo`, Steam-Pfad `Defilade Demo` und `SteamAppId` 5592220 auf 5246700.
2. `prepare.gd`: `custom_user_dir_name` bekommt einen eigenen Namen, z. B. `Defilade-EA-Mods`. Sonst teilen sich Demo und Early Access Profil, Mods und Spielstände.
3. Ziel-App: eigener Name, z. B. `Defilade-EA-Mods.app`, und eine eigene Bundle-ID.
4. Den Render-Thread-Neustart und den Mod-Ordner-Vorrang aus der aktiven App in `boot.gd` des Starters übernehmen. Dann gibt es nur eine Fassung.
5. Bei Spiel-Updates (Early Access aktualisiert oft): App neu erzeugen, weil Kopie und `project.binary` an die alte `.pck` gebunden sind. `installation.json` erkennt das über Größe und Änderungszeit der `.pck`.

## Neu seit 15.12.2026: nativer Mac-Weg auf Nexus

Auf Nexus (mods/3, Optional files) gibt es **„DefiladeSE MacOS (by sirsmoustache)“**, Version 5 vom 15.12. Laut Beschreibung ist das ein Universal-Build (arm64 und x86_64) ab DefiladeSE 1.1.1. Der Hauptfile „DefiladeSE Release“ ist Version 6. Ein Änderungsprotokoll gibt es auf der Seite nicht. Die Seite nennt „Demo / Early Access“, als verifizierte Version steht aber weiter nur 0.1.212.

Der Weg entspricht dem unter Windows, ohne App-Kopie:
1. Das mitgelieferte `libsentry.macos.release.dylib` nach `Defilade.app/Contents/Frameworks/` kopieren. Das Original vorher als `libsentry_orig.macos.release.dylib` sichern.
2. Die Mods kommen nach `~/Library/Application Support/Godot/app_userdata/Defilade/mods/`, mit `DefiladeSE/` und den eigenen Mods.
3. Bei Blockade durch macOS: `xattr -cr` und eine Ad-hoc-Signatur der App.

Geprüft an der Early-Access-App: `Contents/Frameworks/libsentry.macos.release.dylib` ist vorhanden, die App ist schon ad hoc signiert. Das Profil `app_userdata/Defilade` existiert.

Folgen:
- Ein Steam-Update oder „Dateien prüfen“ ersetzt das dylib. Danach muss es neu kopiert werden.
- Den Render-Thread-Fix bekommt man über die Steam-Startoptionen `--render-thread safe`. Early Access startet ebenfalls mit dem experimentellen „Separate“-Thread (Warnung im Log vom 16.12.). Der Neustart-Trick in `boot.gd` entfällt damit.
- Der eigene Starter (App-Kopie, `project.binary`) bleibt als Rückfall, wenn das dylib nicht läuft.

## Spielabhängigkeiten von DefiladeSE

DefiladeSE braucht vom Spiel nur wenig:
- Den Wurzelknoten `/root/Main`, ersatzweise `current_scene`.
- Die Eigenschaften `camera`, `_menu_in_match`, `match_over`, `soldiers`, `squads`, `vehicles` und `player_team` am Spielknoten.

Fehlt eine davon, liefert `get()` nur `null`. Dann fehlen Match-Ereignisse und Zähler, das Laden der Mods funktioniert trotzdem. Beide `.pck` sind verschlüsselt, prüfen lässt sich das daher nur im laufenden Spiel.

## Ergebnis Early Access 0.1.240 (16.12.2026)

- Der native Einbau läuft: Das Bootstrap hängt sich ein, Sentry wird durchgereicht, `/root/DefiladeSE` ist eingehängt, F9 funktioniert.
- `--render-thread safe` in den Steam-Startoptionen wirkt, die Warnung zum experimentellen Thread ist weg.
- Der Spielknoten heißt weiter `/root/Main` mit `res://scripts/core/game.gd`. Vorhanden sind `camera`, `match_over`, `player_team`, `command` (im Match), `Arena` (im Match) und das Ereignis `match_started`.
- `_menu_in_match` bleibt im Match `false`. DefiladeSE 1.1.3 erkennt das Match deshalb über `arena`.
- `soldiers`, `squads` und `vehicles` funktionieren: 30 s nach Matchbeginn sind es 22, 5 und 10. Die leeren Listen im ersten Lauf kamen nur daher, dass 5 s nach dem Start noch keine Truppen aufgestellt waren. **Merke: Einheiten-Proben erst nach dem Aufstellen messen.**
- **Vergleich `game.gd` Demo 0.1.212 mit Early Access 0.1.240** (API-Dumps): Keine einzige Eigenschaft fehlt (956 gleich, 10 neu). Bei 4 Methoden kommt ein neuer Parameter dazu: `apply_blast`, `rebuild_terrain_near`, `_rebuild_terrain_near`, `_strike_picture`. Keine davon nutzen unsere Mods. Neu ist unter anderem `spawn_jet(team, at, seed)`.
- Dump gesichert unter `work/defiladese-ea-1.1.3/ea_0.1.240_match.json`, Demo-Gegenstück unter `~/Library/Application Support/Defilade-Mods/mods/DefiladeSE/dumps/defilade_api_dump.json`.
- Auf Spielseite wird `mod_start/`, `project.binary` und die App-Kopie nicht mehr gebraucht.

## Ungeklärt, im ersten Lauf prüfen

- Ob die Hauptszene in Early Access weiter `res://scenes/main.tscn` heißt. `prepare.gd` liest sie selbst aus, das ist unkritisch.
- Ob DefiladeSE 1.1.x mit dem Spielcode von 0.1.240 zurechtkommt, etwa bei Spielknoten und Signalen. Und ob es eine neuere DefiladeSE-Version für Early Access gibt.
- Ob Early Access neue `.gdextension`-Dateien mitbringt. `prepare.gd` kopiert sie automatisch.
