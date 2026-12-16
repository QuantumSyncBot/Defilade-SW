> Neueste Fassung (lokale Projektkopie v0.2.0, 14./15.12.2026, neuer als die Library-Version 1). Stand Demo 0.1.212. **[EA prüfen]**

# StarWarsMod · Blueprint für eigene Gebäude

Stand 14. Dezember 2026 · Referenzprototyp `lambda_wreck_building` v0.2.0 · Defilade v0.1.212

Ziel ist ein eigenständiges, begehbares Gebäude, das Defilade auf einer Karte selbst setzt. Das abgestürzte Lambda-Shuttle ist das erste Zielmodell. Der aktuelle Referenzbau hat zwei Eingänge und ein Dach, das bei eigener Infanterie im Innenraum ausblendet. **Der Ingame-Test hat bestätigt, dass Soldaten am Rohbau Deckung nehmen.**

## Natives Gebäude zur Laufzeit (v0.2.0) · bevorzugter Weg

Ein Haus von Defilade ist ein Eintrag in `Arena.buildings` mit Räumen, Türen, Fenstern und Bauteilen. Die Arena kann mitten im Match neue erzeugen. Damit entfällt die eigene Registrierung für Besetzen, Fensterplätze und Durchbruch.

```gdscript
arena.building_fits(pos: Vector3, size: Vector2, false)                     # Platz frei?
arena.spawn_building(pos, size: Vector2, seed: int, front: int, storeys: int, church: bool)
game._renav(rect.grow(4.0))                                                  # Wegfindung
game.cover.rebuild_boxes(arena.boxes, arena.box_indices_in(rect.grow(1.0)))  # ohne das: 0 Fensterplätze
```

`pos` ist die Mitte des Grundrisses. Das neue Haus ist `arena.buildings[-1]` mit `rect`, `doors`, `windows`, `rooms`, `parts`, `roof`, `fallen`.

| Funktion | Headless (Seed 125796, 8 × 10 m, ein Stock) | Echtes Match |
|---|---|---|
| Erzeugen | 3 Türen, 2 Fenster, 4 Fensterplätze (Auflage 1,05 m) | offen |
| Besetzen (`command._garrison(haus, brains, false)`) | 6 von 6 Soldaten gehen hinein und bleiben | offen |
| Fensterplätze | Soldaten stehen auf 0,2 m genau an den Plätzen | offen |
| Feuern aus dem Fenster | nicht belegt | offen |
| Durchbruch (`arena.damage_sphere(at, 2.0, 60.0, false, 0.0)`, danach `_renav` und `rebuild_boxes`) | Fensterwand fällt, Weg dort frei, die Plätze dort verschwinden, Haus bleibt stehen | offen: Treffer durch Waffen |
| Verlassen per Befehl | nicht getestet | offen |
| KI wählt das Haus selbst | nicht getestet (`scripts/ai/garrison_hunt`) | offen |

**Fallen**
- `_garrison` erwartet die **Brain**-Knoten (Rückgabe von `game._spawn_rts_man`), nicht die Körper. Mit Körpern meldet es `true` und nichts passiert.
- `Command._window_slots(haus)` liefert nur **freie** Plätze.
- Ein natives Haus lässt sich nicht sauber entfernen. Es bleibt bis zum Matchende, auch beim Entladen des Mods.
- Testvorlagen: `work/building-garrison/probe/` (`run.sh`; `probe.gd` testet den Mod-Knopf, `probe_breach.gd` Besetzen und Durchbruch). Headless stürzt gelegentlich beim Laden ab, dann wiederholen.

**Offene Punkte:** Einkesselung und Rückzug der KI, vollständiger Einsturz, Einnahme, Nachschub, eigene Außenhaut (Lambda) über `parts`, Multiplayer.

## Stockwerke, Treppen und begehbares Dach (Plattenbau)

`spawn_building(..., storeys = 2, ...)` ergibt auch bei 8 × 10, 10 × 12 und 12 × 14 m **kein** Obergeschoss. Treppen und Dach kommen vom Plattenbau:

```gdscript
arena.raise_block(rect: Rect2, storeys: int, seed: int, yard_lo: false, wreck: 0.0, mall: false)
# danach wie oben: _renav und cover.rebuild_boxes
```

Headless, Seed 125796, 12 × 15 m, 3 Geschosse, mitten im Match erzeugt: 3 Türen, 9 Fenster, 16 freie Fensterplätze, 97 `upper_slots`, `has_upper = true`, Treppe von `stair_foot` (Y 0) nach `stair_head` (Y 2,8). Nach dem Besetzen-Befehl standen 8 Soldaten nach 20 s zwischen Y 5,6 und 8,4. Y 8,4 ist die Dachfläche. `command._house_storey_slots(haus, ziel, brains)` liefert Plätze für ein gewähltes Stockwerk. Im echten Match noch offen: Etagenwahl per Klick, Aufstieg aufs Dach, Durchbruch und Einsturz. `raise_block` gibt nichts zurück, das neue Haus ist `arena.buildings[-1]`. Noch nicht als Mod-Knopf eingebaut.

## Inventar der nativen Bauwerke (14.12.2026, aus der Spieldatei gelesen)

Ziel: eigene Gebäude jeder Größe und Form, ohne an die Maße vorhandener Bauten gebunden zu sein.

| Bauwerk | Einstieg | Maße frei? | Stand |
|---|---|---|---|
| Dorfhaus | `arena.spawn_building(pos, size, seed, front, storeys, church)`; `_spawn_building` zusätzlich `farm, barn` | Grundriss ja | Haus getestet. Kirche, Hof, Scheune ungetestet |
| Plattenbau mit Treppe und Dach | `arena.raise_block(rect, storeys, seed, yard_lo, wreck, mall)` | Grundriss und Geschosse | getestet (12 × 15, 3 Geschosse) |
| Halle | `arena.raise_hall(h)` | offen | ungetestet |
| Wachturm | `game.build_tower(at, team)`, `scripts/world/tower.gd` | fest | getestet, imperiale Optik in v0.34.0 |
| Bunker | `game.build_bunker(f, team)` | offen | ungetestet |
| MG-Nest | `game.build_mg_nest(at, team, facing, out)` | offen | ungetestet |
| Panzerstellung | `game.build_tank_pit(at, team, yaw)` | offen | ungetestet |
| Tunnel | `tunnel_net.build_entrance(at, team)`, `build_exit(c, team)` | offen | ungetestet |
| Mauern, Gräben | `wall_net.raise_wall(c, team)`, `trench.gd` | zellweise | ungetestet |
| Stützpunkte | `supply.build_facility / build_fob / build_post / build_outpost` | fest | Optik in `stormtrooper_helmet` |
| Kartenbauten | `parliament.gd`, `capital.gd`, `mall.gd`, `ind_hall.gd`, `comm_tower.gd`, `bridge.gd`, `roof_bridge.gd` | offen | ungetestet |

**Freie Formen sind noch offen.** Die Bauwerke oben bringen ihre Form mit. Der nächste Versuch ist ein eigenes Objekt von `scripts/world/building.gd` mit selbst gesetzten `rooms`, `doors`, `windows` und `parts` in `arena.buildings`. Gelingt das, gelten Besetzen und Fensterplätze für jeden Grundriss. Bis dahin tragen eigene Formen nur Wände und Deckung (Rohbau).

## Optik über ein natives Bauwerk legen (Beispiel Turm)

`stormtrooper_helmet/runtime/tower_skin.gd`: native Meshes unter `tower._model` auf `layers = 0`, eigenes GLB als Kind des Turms, Gruppen `Base, Shaft, Cabin, Roof, Mast, Stubs, Ladder`. `stage` 1 blendet `Mast` aus, `stage` 2 `Roof`, `fallen` stellt das Original her. Eigene Besatzung an Deck blendet Dach und Antennen aus. Maße des Spiels: Deck Y 5,8, Mauerwerk 4,67 m, Leiter bei Z 3,49, Seitenmauern X ±2,1 bis ±4,45. Modellquelle: `work/turm/build_tower.py` (Blender headless).

## Mechanik-Baukasten · was eigene Gebäude vom Spiel nutzen können

Fortlaufend ergänzen, sobald beim Bauen etwas Neues auftaucht. „Belegt“ heißt Headless-Test, das echte Match ist jeweils eigens zu prüfen.

| Mechanik | Zugriff | Frei anpassbar | Stand |
|---|---|---|---|
| Leiter mit Aufstieg | `Tower`: `_markers.M_ladder_foot / _top / _head`; Befehl `command.selected_men = brains`, `command._tower_click(turm)` | Position und Höhe | belegt: Aufstieg einzeln bis 9 m |
| Plattform und Höhe | `_markers.M_deck, M_lip` (vor `finish_now()` ändern) | Höhe | belegt: `upper_y` = 9,0 |
| Stellplätze an Deck | `_markers.M_slot_00…05` mit `normal_x/normal_y` | Position, **nicht** die Anzahl (6) | belegt |
| Fensterplätze im Haus | `cover.rebuild_boxes` aus Wandboxen mit Fenstern | über Haus/Plattenbau | belegt |
| Freie Deckungsplätze | `CoverPoint` + `cover.add_static` | überall | belegt (Rohbau) |
| Treppen, Obergeschosse, Dach | Plattenbau `raise_block` | Grundriss, Geschosse | belegt |
| Kollision und Wegfindung | `arena.add_box` / `remove_box`, `game._renav` | frei | belegt (Rohbau). Turm-Mauerwerk bleibt 4,67 m |
| Zerstörung in Stufen | `Tower.take_blast`, `stage`, `fallen`, Trümmer | Optik je Stufe | belegt |
| Wanddurchbruch | `arena.damage_sphere` | je Wandbox | belegt |
| Fenster beliebiger Größe | eigene Boxen mit `window: Normale, slots: true` (Brüstung plus Sturz), dann `cover.rebuild_boxes` | Breite und Höhe frei | belegt: Plätze bei 0,3 bis 3,0 m Breite |
| Leiter im Inneren hinter einem Tor | Leiter-Marker in die Mitte; `tower._boxes` entfernen, Schacht-Shape in `tower._phys` deaktivieren (Deck-Shapes behalten), eigene Wände mit Lücke, `_renav` | Grundriss und Tor | gelöst in v0.35.0, siehe unten |
| Türen | nativ: `village_doors.gd`, **ein** Drehflügel, an Dorfhäuser gebunden. Eigene Tore: Lücke in der Kollision immer offen, Flügel nur als Optik bewegen | frei, ohne Einfluss auf die Wegfindung | Originaltür aus dem Modell geschnitten (`work/turm/adapt_meshy.py`: Umriss-Prisma, `INTERSECT` je Flügel, `DIFFERENCE` für die Öffnung) |
| Bauphase mit Gerüst | `preview_progress`, `_scaffold` | offen | ungetestet |
| Feuern von oben, Sichtlinie | vom Spiel | offen | ungetestet |
| Tunnel, Mauern, Gräben, Brücken | siehe Inventar | offen | ungetestet |

## Plan · Beobachtungsturm aus dem Meshy-Modell

Quelle `~/Downloads/Meshy_AI_Hoth_Observation_Tower_20261214_generate_low_poly.fbx`: ein geschlossenes Mesh, 28.202 Dreiecke, nur eine Normalmap (keine Farbe), Proportionen wie der Entwurf. Die Kanzel ist massiv, die Sehschlitze sind nur Vertiefungen.

**Wunsch Jose (15.12.):** Eingang durchs Tor, innen hoch, oben heraus. Die Tür bleibt reine Optik und öffnet animiert (wie das Fabriktor), die Lücke in der Kollision ist immer offen. Turmfenster sind reine Optik, die Stellplätze kommen aus den Markern.

Stand Modell (15.12.): `work/turm/meshy/tex/tower_meshy.glb` (mit Meshy-Textur aus `work/turm/textur/`) aus `work/turm/adapt_meshy.py`. Meshy-Texturieren lässt die Form unverändert (0 mm Abweichung), die Schnitte bleiben gültig. Deck Y 7,0, Innenradius 2,30 (Stellplatz-Marker auf Radius etwa 1,8 setzen), Schlitze 8,1 bis 8,7, Knoten `Base, Shaft, Cabin, Roof, Mast, Ladder, DoorL, DoorR` (Flügel öffnen mit X ∓0,62). Kanzel: Original-Ringband gestreckt, mit Zylinder ausgehöhlt, Schlitze per Strahlmessung gefunden.

Grundsatz Jose: vorhandene Teile des Modells verwenden (schneiden, strecken), nichts Eigenes dafür einsetzen.

1. **Modell (Blender-Skript):** auf etwa 10 m skalieren, in `Base, Shaft, Cabin, Roof, Mast` schneiden, Fensterband öffnen, Boden und Brüstung einziehen, Dach um etwa 0,6 m anheben, imperiale Materialien und Schnee, freistehende Leiter auf der Rückseite bei den modellierten Sprossen. Rendering zur Abnahme.
2. **Spielanbindung:** `tower_skin.gd` setzt die Marker (Deck etwa 7 m, Leiter, 6 Plätze) vor der Fertigstellung.
3. **Kollision:** Der Sockel ist breiter als die 4,67 m des Spiels. Sockel schmaler ziehen oder eigene Boxen ergänzen.
4. **Test:** Aufstieg, Feuern, Schadensstufen, Abschalten, normales Bauen mit Gerüst.

Offen: ob der Schaden an der höheren Kanzel richtig zählt und ob die Besatzung aus den Schlitzen feuert.

## Turm mit Innenaufstieg (`runtime/tower_skin.gd`)

Aus dem ersten Test im echten Match (15.12.): Klettern und Laufen an Deck wirkte zäh, Soldaten stiegen ab und wieder auf, ragten aus der Wand und fielen beim Abzug durch.

- **Aufstieg:** 0,8 s nach dem Tor direkt am reservierten Fensterplatz, Leiterzustand beenden. Kein Laufen an Deck.
- **Plätze:** hinter den sechs Schlitzen (0, 44, 91, 180, 270, 317 Grad), Radius 1,5 bei Innenradius 2,3.
- **Abzug:** macht das Spiel selbst (innen unsichtbar). Selbst nach unten setzen lässt sie wieder hochklettern.
- **Sturzschutz:** ohne Platz und ohne Leiter in der Höhe, dann vor das Tor.
- **Drehen:** `rotation.y` vor `finish_now()` setzen, nur 90°-Schritte (Wandkörper sind achsparallel, Größe X/Z tauschen). Vorschau: durchsichtiges Modell an der Maus, R dreht, Ziehen richtet das Tor aus (`dev/tower_spawn.gd`).
- **Dach:** bleibt drauf. Hover-Knopf neben dem Gebäude blendet `Roof` und `Mast` aus (eigener `CanvasLayer`, Position über `camera.unproject_position`).
- **Leuchten:** bündig in dunkler Fassung, Emission etwa 1,3; höher überstrahlt im Spiel.
- **Marker** vor `finish_now()` ändern, Grundwände als dünner Ring außen, `_renav` nötig, kein erneutes `_register()`.
- **Farbe:** getönte Zonen (Rumpf, Anthrazit), kein Rot (Wunsch Jose), Leuchten als Emission plus zwei `OmniLight3D`.
- **Schnee für alle neuen Objekte:** in Blender in Farbe und Rauheit backen. Alles, was nach oben zeigt, und die unteren 15–20 cm in `#DCE3EC`, Roughness 0,9, mit Rauschen als Kante. Verwehungen als eigener Knoten `Snow` um den Sockel, vor dem Tor offen. Rampen und Türflügel nur schwach beschneien.

Headless belegt: 6 von 6 nach 10 s oben und ruhig, Abzug und Einsturz. Im echten Match erneut zu prüfen.

## Bisher umgesetzt

| Stufe | Umsetzung | Nachweis |
|---|---|---|
| 0.1.0–0.1.3 · Erster Versuch | Kompletten Wrack-Prototyp mit Kartenklick aufgebaut. Bei der Freigabe wurde `is_in_match()` abgefragt, das über `_menu_in_match` einen Menüstatus liest. | Live kam die Platzierung wiederholt nicht an. Eine Testvorrichtung mit fest voreingestelltem Match-Status hatte den Fehler verdeckt. |
| 0.1.4 · Sichtbares Objekt | Orangefarbener Quader auf dem Boden in der Bildmitte. Der Mod-Knopf triggert die Aktion direkt. Der Sichtstrahl der Spielkamera liefert den Weltpunkt. | Im laufenden Spiel platziert und verschoben. |
| 0.1.5 · Begehbarer Rohbau | Ein 8 × 12 m großer, oben offener Bau mit sechs nativen Wandkörpern und zwei 3,6 m breiten Eingängen. `Arena.add_box()` registriert die Wände. `_renav()` aktualisiert die Wegfindung im betroffenen Bereich. | Ingame bestätigt. Auf dem Test-Seed waren beide Eingänge offen und Defilade plante den Umweg um die geschlossene Seitenwand. |
| 0.1.6 · Deckung | Bis zu acht blaue Markierungen stehen für native `CoverPoint`-Positionen, vier innen und vier außen. Wandreferenz und Ausrichtung definieren die Schutzseite. `CoverSystem.add_static()` registriert die Plätze. | Das Live-Log bestätigt acht registrierte Plätze. Soldaten nehmen dort laut Ingame-Test Deckung. Defilades Deckungssystem fand die Plätze und erkannte ihre Schutzrichtung. Die Wegfindung erreichte die inneren Plätze über die Türen. |
| 0.1.7 · Dach und Innenansicht | Das Dach ist ein separates Mesh. Eigene lebende Soldaten innerhalb des Gebäudes lösen die Innenansicht aus. Nach dem Verlassen schließt die Ansicht mit kurzer Verzögerung. | Im Godot-Test mit Testfiguren bestätigt. Der Auswahlstrahl erreicht den Innenboden bei sichtbarem Dach. Beim Ausblenden bleiben Wandkollision und alle acht Deckungsplätze aktiv. Auf Defilades Testkarte (Seed 322775) berechnete die Wegfindung Pfade durch beide Türen und um die geschlossene Seitenwand. Live-Test offen. |

## Caveats für den nächsten Bau

- **Eine Instanz pro Test.** Der Knopf ersetzt den vorherigen Rohbau. Beim Versetzen und Mod-Reload werden die alten Wandkörper und Deckungsplätze entfernt. Die Position wird im aktuellen Match gehalten. Dauerhafte Platzierung ist Stufe 4.
- **Platzierung braucht eine freie, ebene Fläche.** Der Footprint prüft zusätzlich 0,75 m Rand pro Seite. Mehr als 0,45 m Höhenunterschied über die Prüffläche, Hindernisse oder fehlender Nav-Bereich führen zur Ablehnung. Die größere Gebäudegrundfläche braucht deshalb nach dem Quader einen eigenen Platzierungstest.
- **Optik, Kollision, Wegfindung und Deckung sind eigene Daten.** Das sichtbare Mesh muss mit Wänden, Türlücken und Deckungsseiten übereinstimmen. `_renav()` bezieht sich auf den nativen Hindernisbereich. `CoverPoint` referenziert den jeweiligen Wandkörper. Die blauen Striche sind Testmarkierungen.
- **Das Dach dient der Innenansicht.** Das Gelände bleibt der begehbare Boden. Die Wände sind feste native Boxen. Physischer Dachschutz, Öffnungen für Feuer aus dem Gebäude, Beschädigung und Einsturz brauchen eigene Tests. Die aktuelle Freigabe gilt für Solo.

## Schritte bis zum integrierten Gebäude

| Reihenfolge | Umsetzung | Fertig, wenn … |
|---|---|---|
| 1 · Dach und Innenansicht | Seit v0.1.7 als separates Mesh umgesetzt. Der native Bunker diente als Referenz für den Ansichtswechsel. | Live einen eigenen Trupp durchs Gebäude schicken. Dach blendet beim Eintreten aus und beim Verlassen wieder ein. Innenpunkte bleiben anwählbar und erreichbar. |
| 2 · Erstes echtes Gebäude-Asset | Das Lambda-Wrack als GLB mit getrenntem Dach und betretbarer Hülle anbinden. Im Modell die Positionen von Türen und Wänden an der getesteten Geometrie ausrichten. Explizite Maße und Marker für Deckung und Eingänge mitführen. | Die Laufwege passen zur sichtbaren Rampe und zum Rumpfbruch. Ein Trupp läuft hinein und hinaus, ohne an der Optik hängen zu bleiben. |
| 3 · Wiederverwendbares Gebäudeprofil | Maße, Wandkörper, Eingänge, Deckung und Dachknoten als Daten erfassen. Dieselbe Platzierung und Registrierung für ein zweites Gebäude mit anderem Grundriss verwenden. | Ein zweiter Grundriss lässt sich über Profil und Modell hinzufügen. Er braucht keine Kopie des Lambda-Skripts. |
| 4 · Feste Kartenintegration | Einen Eintrag mit Karten-ID oder Seed, Position, Drehung und stabiler Instanz-ID hinterlegen. Beim Matchstart einmal erzeugen, sobald Arena und Wegfindung verfügbar sind. Laden, Kartenwechsel und Mod-Reload mit derselben ID prüfen. | Der Bau steht bei einem neuen Match mit derselben Kartenvariante am definierten Ort genau einmal. Beim Entfernen bleiben weder Blocker noch Deckungsplätze zurück. |
| 5 · Gameplay-Rolle nach Bedarf | Für ein statisches Kartenobjekt reicht die Kartenintegration. Falls das Gebäude ein Ziel oder Bauauftrag werden soll, danach Fraktion, Auswahl, Baukosten, Trefferpunkte und Zerstörung definieren. Schäden an einer Wand müssen gegebenenfalls Laufwege und Deckung aktualisieren. | Die gewählte Rolle funktioniert im normalen Spielablauf. Für Multiplayer kommen Synchronisierung und gemeinsame Instanz-IDs als eigene Prüfung dazu. |

**Nächster Versuch nach dem Live-Test** ist die Lambda-Wrackhülle mit abtrennbarem Dach. Rampenöffnung und Rumpfbruch werden an die begehbaren Durchgänge angepasst.

## Fortschreibung und Code-Anker

Pro Stufe hier Version, Änderung, Test und Ergebnis ergänzen. Headless-Nachweise und Beobachtungen aus dem laufenden Gefecht getrennt festhalten.

- `mods/lambda_wreck_building/main.gd` enthält `place_in_view_center()`, `placement_floor()`, `build_walls()`, `add_cover_point()`, `clear_building()`. `friendly_interior_occupied()` prüft die Belegung in lokalen Gebäudekoordinaten, `_process()` blendet `CutawayRoof` ein und aus.
- `mods/stormtrooper_helmet/main.gd` enthält `sync_imperial_post()` und `set_imperial_post_view()` für die vorhandene Bunker-Innenansicht.
- `work/lambda-deckung/test/match-engine.log` dokumentiert Deckungsrichtung, Erreichbarkeit und Rückbau auf dem ursprünglichen Karten-Seed.
- `work/lambda-dach/test/physics-engine.log` dokumentiert Dachansicht, Auswahlstrahl und Rückbau mit Testfiguren. `work/lambda-dach/test/match-engine.log` dokumentiert zusätzlich die native Wegfindung.
- `StarWarsMod-Fahrzeug-und-Weltobjekt-Blueprint.md` enthält den gemeinsamen Rahmen für Modellmaßstab, Physik und Objektprofile.
