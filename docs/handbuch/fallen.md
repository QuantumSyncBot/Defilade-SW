# Fallen: was schon einmal schiefging

Vor jedem neuen Feature lesen. Neue Fallen sofort ergänzen (ein Stichpunkt, mit Version und Datum).

## Stabilität und Laden
- **Experimenteller Render-Thread** („Separate“) führte in der Demo zu Abstürzen ohne Fehlermeldung. Lösung in EA: Steam-Startoption `--render-thread safe`. `override.cfg` ignoriert das Spiel.
- **Kein Mod-Reload mitten im Match** über F9. Das hat wiederholt zu Abstürzen geführt. Für jeden Test die App mit Cmd+Q beenden und neu starten, die geladene Version im Log prüfen. Fenster schließen oder ins Menü gehen reicht nicht.
- **Zu schwere Modelle:** Ein Meshy-APC mit 2,29 Mio. Dreiecken, 100 MB und kaputten PNGs war Hauptverdächtiger für Abstürze. Gelöst durch Decimate auf etwa 30k Dreiecke und 2048er JPEG (`utility_low.glb`). Budget: Fahrzeuge und Gebäude unter etwa 30–60k Dreiecke, Texturen 1–2K.
- **„Imperium AN“ baut alles auf einmal um.** Das ist ein Ruckel- und Absturzrisiko. Seit Demo 0.28.5 kommt höchstens ein neues FOB pro Durchlauf dazu. Umbauten werden portioniert.
- **Laser- und Schusseffekte** erzeugten bei mehreren Fahrzeugen und 4× lange Frames bis zum Absturz. Effekte und Lichter wiederverwenden (Pool), Infanterie- und Walker-Effekte getrennt messen.

## Spielzustand und Tests
- **Testaufbau mit vorgegebenem Spielzustand verdeckt Fehler.** `is_in_match()` las `_menu_in_match`, der Test hatte ihn auf „wahr“ gesetzt, im Spiel kam die Platzierung nie an. In EA bleibt `_menu_in_match` im Match `false`. Das Match deshalb über `arena` erkennen (wie DefiladeSE 1.1.3).
- **Probes zu früh:** 5 s nach Matchbeginn sind `soldiers`, `squads` und `vehicles` noch leer. Erst nach dem Aufstellen messen.
- **Methodenrückgabe ist kein Nachweis.** `command._garrison` gibt `true` zurück und bewirkt nichts, wenn Körper statt Brain-Nodes übergeben werden. Wirkung immer im Spielzustand prüfen.
- **Headless, Engine-Test und echte Partie getrennt protokollieren.** Etwas, das headless bestanden hat, ist im Spiel noch nicht gesehen. So muss es auch in der Übergabe stehen.
- **Alte Stände überschreiben neue:** Mehrere Chats und ZIP-Kopien arbeiteten am selben Mod. Lösung: Git, ein Thema pro Branch.

## Kollision, Navigation, Deckung
- **Asset Exporter ≤ 0.7.0 erzwang `built=true`.** Der Spielabschluss wurde übersprungen und die Gebäude hatten **keine Kollision**. Bauzustände nie hart setzen, sondern die Spielfunktionen nutzen.
- **Optik, Kollision, Wegfindung und Deckung sind getrennte Daten.** Nach `Arena.add_box()` kommen `_renav(rect.grow(4))` und `cover.rebuild_boxes(...)` (`rect.grow(1)`). Ohne `rebuild_boxes` gibt es null Fensterplätze.
- **Begehbare Häuser:** Wände nie ausblenden und keine geschlossenen Volumen darüber setzen. Nur Außenhaut und Dach-Deck, gekoppelt an die Sichtbarkeit des Originaldachs.
- **Großer AT-AT:** Der Leopard-Router plant Engstellen, die der 22,5-m-Walker nicht passieren kann. Folgen sind Vor- und Zurücksetzen und „Breakdance“. Mehr Gebäudeschaden löst das nicht, es braucht eine eigene Boden-Navigation.

## Karte und Erkennung
- **Die Karte ist prozedural.** Feste Positionen aus Screenshots gelten nur für ihren Seed. Erkennung läuft über Geometrie, Material und Shader. Bauernhof, Park und Brunnen fehlen auf manchen Karten.
- **Zu breite Erkennung:** Welt-Theme 0.10.30 färbte auch den imperialen Hangar zivil. Ziele eng erkennen und Ausnahmen explizit machen.
- **Rückbau vergessen:** ausgeblendete Originale, ersetzte Instanzen (MultiMesh auf ~0 skaliert) und erzeugte Nodes beim Entladen und beim Kartenwechsel zurücksetzen. In der neuen Struktur übernimmt das `sw_core/lifecycle`.

## Blender und Export
- **glTF übernimmt keine Mix-Faktoren.** Kontraste müssen ins Bild eingerechnet werden (`imperial_panels_soft.png`).
- **Bake zu dunkel:** Wenn alle Faktoren multipliziert wurden, lag die Helligkeit bei etwa 10 %. Ziel ist ein Mittelwert um 0,43: Grundfarbe ×1,45, Paneeltextur 50 %, AO mindestens 0,62, Kavität mindestens 0,8, Schnee nicht mitbacken.
- **Abgebrochener Bake** hinterlässt BK_-Materialien. Vorher immer `bake_prepare` neu ausführen, die Bake-Collection muss render-sichtbar sein, die Engine danach wieder auf EEVEE stellen.
- **Sichtbare Backfaces** (Frost Sentinel): Silhouette und sichtbare Seiten nach dem Vereinfachen prüfen.

## Fehlversuche aus den GPT-Chats

- **Begehbares Lambda-Wrack v0.1.0–0.1.3.** Meldung erschien, Platzierung blieb aus. `is_in_match()` las über `_menu_in_match` den Menüstatus. Der isolierte Test hatte diesen Status voreingestellt. Ein zusätzlicher Kartenklick über einen zweiten Mod machte den Ablauf ebenfalls anfällig. Der direkte Mod-Knopf mit Kamerastrahl zum Boden belegte zuerst die Platzierung eines Quaders. Anschließend den kleineren begehbaren Rohbau separat geprüft. Der frühe Footprint von ungefähr 26 × 21 m verschärfte die freie/ebene-Fläche-Bedingung, genaue Maße dieses frühen Versuchs **unsicher**.
- **Besetzen meldete Erfolg mit falschen Objekten.** `command._garrison` kann `true` zurückgeben und nichts bewirken, wenn Körper statt Brain-Nodes übergeben werden. `_window_slots` zählt freie Plätze. Ohne `cover.rebuild_boxes` nach dem Bau gab es im Test null Fensterplätze. Eine erfolgreiche Methodenrückgabe allein war beim Test kein ausreichender Nachweis.
- **Obergeschoss am normalen Haus.** `spawn_building(..., storeys = 2, ...)` lieferte bei 8 × 10, 10 × 12 und 12 × 14 m kein Obergeschoss. `arena.raise_block` lieferte beim Plattenbau Etagen, Treppe und Dachplätze. Ein nativ erzeugtes Gebäude blieb im getesteten Weg beim Entladen bis zum Matchende stehen.
- **Turm-Innenaufstieg.** Im ersten Ingame-Test wirkten Klettern und Decklauf zäh. Soldaten stiegen ab und wieder auf, ragten aus Wänden und fielen beim Abzug durch. Manuelles Heruntersetzen konnte erneutes Hochklettern auslösen. Die Projektkopie beschreibt den späteren Ansatz mit nativem Abzug, versetzten Reservierungsplätzen, Sturzschutz und visuellem Tor. Headless bestätigt, erneuter Live-Test offen.
- **Bunker-Dachansicht 0.30.8/0.30.9.** Der erste Ansatz prüfte den falschen Zustand `bunker`. Der begehbare Ringkorridor hängt im Prototyp an `dug`. Jose meldete, dass der frühere Fix im Spiel nicht funktionierte. Die korrigierte Zustandsprüfung war im Engine-Test erfolgreich. Der konkrete damalige Live-Nachweis blieb offen. Beim Meshy-Replacement den Öffnungs-/Innenansicht-Code mitnehmen. Das Sichtproblem „durchschauen“ separat prüfen.
- **Großer AT-AT im Wald und in der Stadt.** Der Leopard-Router plant selbst für Engstellen, die der Walker mit Füßen und beim Drehen nicht frei hat. Beobachtet wurden Vor-/Zurücksetzen, Drehwechsel und „Breakdance“. Baumfällen, Umwege und Wandtritt lösten Einzelprobleme. Mehr Gebäudeschaden allein löst die Breiten- und Wendefrage nicht. Fußkontakt, Wegbreite und Treffermesh getrennt betrachten.
- **Laser-FX.** Nach Soldaten-/AT-AT-Schusseffekt-Änderungen meldete Jose starke Ruckler beim Feuern bis zum Absturz, besonders mit mehreren Fahrzeugen und 4×. Mod aus lief in seinem Vergleich. AT-AT aus allein half laut frühem Bericht nicht. 0.31.11 setzte den Infanterielaser zurück. Bewiesene Ursache des Absturzes oder vollständige Beseitigung der Regression **unsicher**. Separat brach später ein kompletter Schneekarten-Test in der Kollisionsphysik ab. Zusammenhang mit dem Laserproblem **unsicher**.
- **Neue Lambda-ID im nativen Produktionskatalog.** `Vehicle.Kind` war in der Demo lesbar und schreibgeschützt. `SupplyNet.train_at()` nahm ID 29 an, lieferte aber ein Standardfahrzeug ohne Flugcontroller, buchte 0 Mann und rechnete es nicht als Fluggerät. Eine modseitige ID für Auswahl/Befehle ist bereits erprobt. Eine vollwertige native Typregistrierung für Produktion/Statistik/Speichern/Netzwerk war damit nicht gewonnen. Die native Black-Hawk-Hülle blieb der kompatible zweite Weg.
- **Helipad-Zuordnung und Einstieg.** Im Test mit zwei Pads stand ein Black Hawk auf dem ersten statt zweiten, bei vier Pads landeten Shuttles auf zwei/drei statt drei/vier. Vorhandenes Fluggerät am Platz, Heimatpad und Reservierung sind getrennte Zustände. Ein gemeinsamer Gesamtzähler allein verhinderte Doppelbelegung in gemischten Aufträgen nicht. Beim Boarding liefen Trupps an Einstiegsstellen im Kreis. Eine Kaserne hinter einer Mauer war einmal ein beobachteter Workaround, Erklärung **unsicher**.
- **Welt-Theme 0.10.30 färbte zu breit.** Der zivile Look traf auch den imperialen Hangar und den Anbau am Hof. 0.10.31 stellte für diese Vorbilder die kühle Fassade und das frühere Dach wieder her. Beim beobachteten Hof lag das passende Haus etwa 18,7 m vom Hangar entfernt. Code suchte den nächsten geeigneten Dachanker bis 24 m. Dach/Wand stimmten im Modelltest mit der Vorversion überein. Verifikation derselben Ansicht im Live-Match war in diesem Chat offen.
- **Wracklesbarkeit und Frost Sentinel.** Der TIE-Striker/Fallen-Titan-Entwurf wirkte zunächst zu aufgesetzt. Fehlende Aufschlagspur und Trümmer wurden bemängelt. Ansatz danach: flach auf einer Flügelseite, sichtbare Rutsch-/Schürfspuren, aufgehellte Metallflächen, Schnee und Rauch sparsam. Beim Frost Sentinel war sichtbares Backface ein Problem. Spätere Vereinfachung deswegen gegen Silhouette und sichtbare Seiten prüfen.
- **Karten- und Installerannahmen.** Aktiver Demo-Launcher und öffentlicher Starter hatten unterschiedliche Boot-Dateien. `override.cfg` war laut Projektbefund wirkungslos. Das experimentelle Render-Thread-Setup „Separate“ war mit Abstürzen assoziiert. Der erfolgreiche EA-Start nutzte den sicheren Modus. Renderfehler, Modfehler und headless Ladeabbrüche getrennt protokollieren.
