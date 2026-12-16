> Stand Demo 0.1.212 (Library-Version 14, 13.12.2026). Code-Anker zeigen auf `archive/demo/mods/`. **[EA prüfen]**

# StarWarsMod · Blueprint für Fahrzeuge und Weltobjekte

Stand 13. Dezember 2026 · Defilade v0.1.212 · Stormtrooper 0.31.35 · Welt-Theme 0.10.34

Ziel ist ein gemeinsamer Weg vom GLB zum eigenen Objekt im Match. Für das nächste Modell sollen ein ausgefülltes Profil und die Assets reichen. Ein Wrack kann frei auf der Karte stehen. Ein Fahrzeug kann eigene Fahreigenschaften, Waffen und Passagiere haben und später in der Fabrik bestellbar sein.

## 1. Was heute vorhanden ist

| Bereich | Stand | Was offen ist |
|---|---|---|
| GLB und Platzierung | GLB-Import und Kartenklick sind angebunden. Das Platziermenü bietet native Fahrzeuge und den eigenständigen Lambda-Transporter an. | Durchgängiger Import und Kartenklick für eigene Objektprofile, Drehvorschau und Platzprüfung. |
| Ersatzfahrzeuge | AT-AT auf dem blauen Leopard, imperiale Fahrzeugmodelle, animierte Walker-Beine, Mündungsmarker, eigene Schussoptik und Walker-HUD. | Eigener Typ, der separat neben einem unveränderten Leopard gebaut werden kann. |
| Fahrzeugklasse | Die Lambda registriert eine eigene Typ-ID in der nativen Fahrzeugliste. Spielermarkierung, Auswahl, Bewegung, Halt und Aufräumen wurden mit Defilades Klassen im Engine-Test geprüft. | Vollständiger Matchtest, Gruppenlisten und Typanzeige in nativen Statistiken. |
| Waffen | Die AT-AT-Kanone nutzt das native Geschoss, zwei sichtbare Pulse und einen Einschlag. Der Mod greift beim Erzeugen des Geschosses in dessen Darstellung ein. | Eigenes Projektil mit eigenen Flugdaten und Schaden sowie abgestimmte Reichweite für Zielwahl und Feuerfreigabe. |
| Kollision | Die Lambda besitzt einen eigenen Rumpfkollider und eine Größenprüfung für den Landeplatz. Der 22,5 m hohe AT‑AT nutzt bewegliche Formen an Rumpf, Kopf, Beinen und runden Füßen. | Navigation, Bewegungs-Footprint und Trefferzonen getrennt abstimmen. Kollision und Treffer an Engstellen im Match prüfen. |
| Passagiere | Die Lambda hat Platz für zehn Soldaten. Direktes Einsteigen eines Acht-Mann-Trupps in Bugnähe, Mitfahrt, Ausstieg und Freigabe beim Mod-Reload wurden im Engine-Test geprüft. | Einen vollständigen Trupp, blockierte Einstiege und Beschuss im Match prüfen. |
| Produktion | Die Lambda-Karte im Fahrzeugreiter nutzt Defilades Kartenklasse, Supply, Mannschaft und Bauzeit. Bestellungen wählen ein fertiges, versorgtes Helipad. Der Mod bietet zwei Produktionsvarianten. | Registrierung des eigenen Typs im nativen Auftragskatalog, Feldreparatur des unabhängigen Typs und Übertragung auf Bodenfahrzeuge an der Fabrik. |
| Weltobjekte | Holotisch, Außendeko und Schnee-Wracks zeigen, wie Modelle in der Arena montiert und positioniert werden. Der BMP-Ersatz hängt aktuell am Originalwrack. | Freie, reproduzierbare Platzierung mit eigener Kollision, KI-Wegfindung, optionaler Deckung und Wiederherstellung beim Laden. |
| Stabilität | Bei Feuergefechten wurden lange Frames gemessen. 0.31.11 stellt den Soldatenlaser auf den früheren Pfad zurück. | Vergleich im Match nach Rollback, Belastung bei mehreren Fahrzeugen und 4×, Multiplayer und Replay. |

## 2. Kopiervorlage pro Objekt

Die Feldnamen sind ein Vorschlag für das künftige Mod-Profil. Der aktuelle Mod lädt dieses YAML noch nicht. Werte in spitzen Klammern ersetzt du pro Objekt. Abschnitte für Fahrt, Waffen, Transport und Produktion sind optional.

```yaml
id: <stabile_mod_id>
name: <Anzeigename>
type: <prop | obstacle | vehicle>
model: models/<datei>.glb
icon: icons/<datei>.png
placement:
  scale: 1.0
  yaw_deg: 0
  ground_offset_m: 0.0
  slope_policy: <terrain_follow | upright>
  map_placements: [] # Optional Seed oder Karten-ID, Position und Drehung
collision:
  movement_shapes: [] # Form, Größe, Position, Drehung
  navigation_footprint_m: <Breite und Länge bei Vorwärtsfahrt>
  turn_clearance_m: <Freiraum für den Ausschwenkbereich>
  hit_zones: [] # Zonen-ID, Form und optionaler Knochen/Marker
  cover_slots: [] # Position, Blickrichtung und Deckungshöhe
vehicle:
  base_kind: <verwendeter nativer Typ für die Erstintegration>
  movement:
    forward_mps: <Wert>
    reverse_mps: <Wert>
    acceleration_mps2: <Wert>
    braking_mps2: <Wert>
    max_turn_deg_s: <Wert>
    corner_speed_mps: <Wert>
    lateral_grip: <Wert>
  weapons:
    - id: main
      muzzle_markers: [Muzzle_Main]
      range_m: <Wert>
      reload_s: <Wert>
      projectile: <native_shell | eigenes Profil>
      projectile_speed_mps: <Wert>
      damage: <Wert>
  transport:
    seats: [] # Sitzmarker, ein Eintrag pro Passagier
    boarding_markers: [Board_Rear]
    exit_markers: [Exit_Rear]
  production:
    building: <factory | helipad>
    supply_cost: <Wert>
    manpower_cost: <Wert falls verwendet>
    build_time_s: <Wert>
    unlock: <Voraussetzung oder leer>
```

**Asset vorbereiten.** In Blender Maße in Metern, Bodenauflage auf Höhe null und Modellursprung sinnvoll am Rumpf setzen. Vorwärtsachse mit dem verwendeten Defilade-Modell abgleichen. Drehbare Baugruppen einzeln exportieren oder an Bones hängen. Marker für Lauf, Einstieg und Sitze stabil benennen. Deko wie Seile und Anbauteile braucht normalerweise keine eigene Form. Für jedes Objekt zuerst eine grobe Form pro relevantem Teil bauen und Maße im Spiel prüfen.

## 3. Referenz A · Bergungsgleiter als freies Wrack

1. **Platzieren.** Den bestehenden Kartenklick aus `placement_point()` verwenden. GLB unter einem vom Mod verwalteten Arena-Knoten erzeugen, an den Boden setzen und drehen. Die Einträge pro Karte oder Seed speichern, sobald dieselbe Platzierung reproduzierbar ist.
2. **Blockieren.** Drei einfache Kollisionsformen für Rumpf und beide Gondeln. Bergearm und Seil bleiben Deko. Ein Soldat und ein Fahrzeug bekommen je einen Bewegungsbefehl auf die andere Seite. Prüfen, ob beide den Umweg finden, statt am Wrack stehen zu bleiben.
3. **Deckung.** Wenn das Wrack Deckung geben soll, Deckungspositionen und Ausrichtung in Defilade registrieren und mit KI testen. Ein physischer Collider allein bestätigt weder Deckung noch Wegfindung.
4. **Lebenszyklus.** Bei Kartenwechsel und Mod-Reload alte Instanzen entfernen. Dieselbe Platzierung darf nach Reload nur einmal existieren.

## 4. Referenz B · Eigener Gleiter als Transporter

1. **Zur Einheit machen.** Eigene Profil-ID und eigener Mod-Menüeintrag. Die native Fahrzeugklasse ableiten, mit Team und Position initialisieren und im Match registrieren. Die bestehenden Listen für Fahrzeuge, Selektion und Befehle sowie die Behandlung bei Tod prüfen. Für die Lambda sind Typ-ID, Mod-ID und Spielerbesitz bei der Match-Registrierung gesetzt. Defilades UI greift bei unbekannten Typnummern teilweise auf einen eingebauten Eintrag zurück. Die Lambda hat deshalb eine eigene Auswahlkarte. Gruppenlisten und Statistiken brauchen eine eigene Anbindung.
2. **Fahrgefühl abstimmen.** Erst Höchsttempo und Bremsweg messen. Dann S-Kurs, 90°-Kurve, Rückwärtsfahrt und Steigung. Seitliche Trägheit soll die tatsächliche Linie beeinflussen. Nick- und Rollbewegung der Hülle dienen anschließend der Darstellung. Für den AT-AT dieselbe Schnittstelle verwenden und Schrittfrequenz, Drehrate und Fußkontakt gemeinsam abstimmen.
3. **Waffen verbinden.** Mit einem nativen Geschoss beginnen. Gegner knapp innerhalb und außerhalb der Soll-Reichweite aufstellen und prüfen, wann die Einheit zielt und feuert. Ein eigenes Projektil danach separat mit definiertem Flugtempo, Aufprall und Schadenszuordnung testen. Beim AT-AT bleiben zwei sichtbare Pulse für einen nativen Einschlag ein eigenes Darstellungsprofil.
4. **Trefferzonen prüfen.** Für den AT-AT bieten sich je eine Box für Rumpf und Kopf und eine grobe Zone pro Bein an. Schüsse müssen an der sichtbaren Stelle treffen oder durch den Spalt unter dem Bauch gehen. Bewegungs-Footprint separat behandeln. Zonenschaden und Einknicken folgen nach dem Basistest.
5. **Transport anbinden.** Native Ein- und Ausstiegsbefehle mit Plätzen und Markern verbinden. Bei einem blockierten Heck soll der Befehl eine erkennbare Rückmeldung geben oder einen erlaubten alternativen Einstieg nutzen. Testfolge: Gruppe steigt ein, fährt mit, steigt aus. Gleiche Position einmal in Deckung und einmal mit Feindkontakt testen. Der vorhandene Ansatzpunkt `_draw_board_why()` kann helfen, Befehl, Weg zum Einstieg und eigentlichen Einstieg zu unterscheiden.
6. **Produktion anbinden.** Für Fluggeräte das Helipad verwenden, für Bodenfahrzeuge die Fabrik. Gelände, Kosten, Bauzeit, Storno und Verlust des Gebäudes definieren. Prüfen, welche eingekauften Typen Defilades Produzent tatsächlich klassifiziert und erzeugt. Wenn die Typ-ID dort fehlt, kann der Mod die Aufträge verwalten und an der fertigen Produktionsstätte ausgeben. Für Fabriken sind außerdem das vorhandene Tor, die freie Ausfahrt und der Rally-Punkt Teil der Integration.

### Lambda · Modellmaß, Flug und Landung

Die Ausmaße der Lambda in der ausgeklappten Anflugpose betragen 23,70 m Länge, 32,72 m Spannweite und 36,21 m Höhe. Für diese drei Vorgaben wird der GLB entlang seiner drei Achsen kalibriert. Die gefaltete Landepose ist rund 19,61 m breit und 23,62 m lang. Der eigene Rumpfkollider misst 14,64 × 6,00 × 22,56 m und schwebt mit dem Modell. Rampenposition sowie Anlauf- und Sammelpunkte der Soldaten sind auf den größeren Rumpf abgestimmt.

Ein normaler RTS-Bewegungsbefehl startet den eigenständigen Lambda-Flug. Das Shuttle steigt mit einklappendem Fahrwerk auf, klappt die Flügel aus und fliegt mit bis zu 24 m/s. Die Mindestflughöhe ist im ebenen Gelände 30 m. Höhenproben vor und seitlich der Fluglinie können sie anheben. Der physische Rumpf bewegt sich in der Höhe mit. Defilade liefert Auswahl und Befehle. Die Lambda führt die Zwischenpunkte und die native Befehlsschlange in der Luft ab. Am letzten Punkt bremst sie und hält die Höhe. **Stop** bremst und löscht die Flugbefehle. **Land** prüft zunächst den Boden darunter und sucht bei Bedarf in bis zu 52 m Entfernung nach einer geeigneten Fläche. **Land & Unload** nutzt denselben Anflug und löst den Ausstieg nach dem Aufsetzen aus. Wenn alle geprüften Flächen belegt sind, wartet das Shuttle mit einer HUD-Meldung und prüft erneut. Der Erstspawn nutzt die importierte Landesequenz. Detailtrefferzonen für die ausgeklappten Flügel stehen aus.

Die Flugsteuerung hält `dest`, `_route`, `_leg` und `route_queue` an den nativen RTS-Befehlen. `_current_leg()` liefert den aktiven Wegpunkt. Bei einem neuen Flugziel erstellt `_owe_plan()` eine direkte Route ohne Bodenplaner. Nach der Wegpunkterkennung rückt der Mod zum nächsten Zwischenpunkt vor oder meldet den erreichten Befehl über `_arrived()` an Defilade. Der eigene Status für Landung und Ausstieg bleibt unabhängig von der Befehlsankunft. Der Kartenwechsel und Mod-Reload räumen Auswahlkarte, Weltmarker und Passagierreservierungen über ihre bestehenden Aufräumwege auf.

Defilades Weltmarker verwendet für die neue Typnummer einen vorhandenen Figuren-Fallback. Die Lambda erhält zusätzlich ihre eigene Silhouette am projizierten Weltmarker und den Tooltip **Imperial Lambda Shuttle**. Die Auswahlkarte blendet die nativen Widgets über deren Sichtbarkeitsebene aus. Defilades laufende Transparenzwerte bleiben dabei erhalten. Sichtbare Mod-Texte in Gefechten und Menüs werden auf Englisch gepflegt.

Seit v0.31.29 übernimmt die gelandete Lambda Soldaten mit aktiver Einstiegsreservierung direkt in die Kabine, sobald sie bis auf drei Meter an den Anlaufpunkt vor dem Bug herankommen. Der Einstieg nutzt Defilades Passagierverwaltung mit demselben Soldaten und behält Trupp, Lebenspunkte und Sitzplätze bei. Dadurch entfällt das Einfädeln auf den letzten Metern. Acht dicht stehende Soldaten, eine aufgehobene Reservierung und ein weiter entfernter Soldat wurden im Engine-Test geprüft. Ein- und Ausstieg sind an die Landung gebunden. Der Anmarsch bis zum Bug nutzt Defilades Soldaten-Wegfindung. Seit v0.31.32 verteilt die Lambda die Anlaufpunkte auf fünf leicht versetzte Positionen vor dem Bug.

Bei gelandeten BLUFOR-Transporthelikoptern nutzt die Demo denselben Grundsatz für bereits reservierte Soldaten in bis zu 4,5 m Entfernung vom Einstieg. Der native Helikopterzustand und der Weg zur Tür bleiben Teil der Prüfung.

### Lambda · Produktion und zwei Integrationsvarianten

Ein Linksklick auf **Vehicles → Lambda Shuttle** startet den Auftrag. Bei einem ausgewählten, freien BLUFOR-Helipad wird dieses bevorzugt. Ohne Auswahl oder wenn der ausgewählte Platz belegt ist, wird ein anderer freier, versorgter Platz gewählt. Die Karte verwendet Defilades Produktionskartenklasse für Start, Sperrstatus, Bauzeit, Fortschritt und Rechtsklick zum Stornieren. Supply und Mannschaft richten sich nach dem Black-Hawk-Angebot. Bei **Independent** verwaltet der Mod den Bauauftrag und erstattet beim Storno oder Verlust des Helipads vor Auslieferung. Bei **Black Hawk** bucht und baut Defilade. Der Fortschritt kommt vom Helipad, beim Storno gilt die von der nativen Warteschlange zurückgegebene Buchung. Die Gutschrift der Mannschaft unterliegt Defilades natürlichem Mannschaftslimit. Gebaute und bestellte Fluggeräte zählen zum gemeinsamen Platzlimit. Die Platzwahl zählt anwesende Hubschrauber und ihr gespeichertes Heimatpad. Ein gemeinsames Platzlimit reicht bei gemischten Aufträgen nicht aus. Native Hubschrauber kennen die Lambda-Reservierung nicht. Die Seitenleiste wählt deshalb auch für native Helikopter einen freien Platz aus derselben Liste und gibt ihn als Produktionsstätte an Defilade weiter. Die native Warteschlange bleibt für deren Bau und Auslieferung zuständig. Die freie Platzierung der Lambda bleibt im Extras-Menü verfügbar und verwendet keinen Produktionsplatz.

| Airframe | Auslieferung | Im Spiel |
| --- | --- | --- |
| **Independent** | Eigenständige Lambda in Originalgröße. Sie nutzt einen freien Landeplatz am Helipad oder in dessen Nähe und wird nach dem Aufsetzen registriert. | Eigene Typ-ID, Rumpfkollision, Flugsteuerung, Landebefehle, Auswahlkarte und zehn Plätze. |
| **Black Hawk** | Die native Warteschlange liefert einen Black Hawk an sein Heimatpad. Der Mod hängt nach `Facility.produced` das Lambda-Modell an dieses Fahrzeug. | Flugsteuerung, Nachschub, Transport und Typanzeige bleiben Teil des Black Hawk. Beim Entladen des Mods erhält das fertige Fahrzeug seine Originaloptik. Ein offener Auftrag läuft als regulärer Black Hawk weiter. |

Die Auswahl **Lambda airframe** im F9-Modmenü gilt für neue Aufträge. Bei einem Vergleich beiden Varianten denselben Flugweg, Ein- und Ausstieg und Beschuss geben. Die Demo erkennt `BLACKHAWK` über `SupplyNet.aircraft_unit()` als Fluggerät. Die neue Lambda-ID und der Airstrike fallen aus dieser Klassifikation. `_pad_taken()` erkennt Helikopter am Platz anhand ihrer Position. Die Produktionsobergrenze der Demo zählt auch bestellte Hubschrauber. Der Airstrike geht bei Fertigstellung in den separaten Einsatzvorrat. Im Engine-Test legte ein Klick auf die Airstrike-Karte bei einem verfügbaren Einsatz keinen zweiten Produktionsauftrag an. Bei nativer Apache-Produktion im Engine-Test entsprach der gespeicherte Rückkehrpunkt dem produzierenden Helipad. Der Wert blieb beim Versetzen des Apache an einen anderen Platz erhalten. Die räumliche Belegung wechselte dabei zum zweiten Platz. Die automatische Rückkehr bei leerer Munition und das Verhalten nach Verlust des Heimatplatzes brauchen noch einen Flugtest.

**Grenze der nativen Produktion.** In der Demo akzeptiert `SupplyNet.train_at()` die Lambda-ID 29, bucht dafür 0 Mann und lässt die ID beim Fluggerätelimit außen vor. Die native Auslieferung erzeugt ein Standard-`Vehicle` mit der Nummer 29. Der Flugcontroller fehlt. Die native `Vehicle.Kind`-Tabelle der Demo ist schreibgeschützt. DefiladeSE bietet in diesem Stand Fahrzeugereignisse und Zugriff auf vorhandene Fahrzeuge. Ein Registrierpunkt für neue Fahrzeugtypen fehlt in dieser Oberfläche.

**Entscheidung für weitere Units.** Wenn eine native Fahrzeugrolle passt, nutzt der Mod deren Auftragskette und versieht die fertige Einheit mit dem eigenen Modell. Für eine eigenständige Rolle wie den Lambda-Flug bleibt die Solo-Mod-Einheit der Testweg. Sobald der Loader eine unterstützte Typregistrierung anbietet, braucht ein erster durchgängiger Test dieselbe stabile Mod-ID für Typdefinition und Spawn, Produzent und Kosten, Auswahlkarte und Statistik. Danach folgen Laden und Host/Client, falls die unterstützte Umgebung diese Modi bereitstellt.

Im Spieltest erschienen Passagiere der eigenständigen Lambda in der Nähe der Absturzstelle. Ein eigener Respawn wurde dafür nicht ergänzt. Truppzuordnung, Lebenspunkte und Verhalten bei verschiedenen Absturzorten stehen noch zur systematischen Prüfung aus.

### AT-AT · Route, Fußkollision und Bäume

Unter **F9 → AT-AT variant** bestimmt **Classic Leopard** die ursprüngliche Modellgröße von rund 10,34 m und verwendet Defilades Leopard-Kollision. **Full size (22.5 m)** ist die Voreinstellung und nutzt die eigenen beweglichen Kollisionsformen und Hindernisprüfungen. Beide Varianten verwenden den Leopard als Träger und dieselbe modseitige Laufanimation und Laseroptik. Die Einstellung gilt für neu konvertierte Leopards, sodass beide Varianten im selben Match geprüft werden können.

Der laufende AT‑AT wird weiterhin über den blauen Leopard geführt. Dessen Navigation plant den Fahrweg, während die Kollisionsformen des 22,5 m hohen Walkers der Pose folgen. Der Leopard ist 3,73 m breit. Der ursprüngliche Außenabstand der runden Fußkollisionen beträgt im Stand 14,64 m. Der native Routencheck akzeptiert im Engine-Test eine acht Meter breite Passage, die für den Walker zu schmal ist. Im Match zeigte der Walker am Waldrand wiederholtes Drehen und Vor- und Zurücksetzen.

Die Baumerkennung folgt der voraussichtlichen Bewegung der Füße über bis zu 1,8 m Vorlauf und bis zu 15° Drehung. Defilades Baumlogik entfernt getroffene Stämme und aktualisiert die freigewordenen Navigationsflächen. Seit v0.31.27 löst das Fällen allein keine Neuplanung aus. Stämme vor dem Walker und am ausschwenkenden Fuß wurden im Engine-Test vor dem Kontakt entfernt. Seitliche Bäume und feste Hindernisse blieben stehen.

Feste Hindernisse werden im Solo-Match mit einem Ausschwenkradius von rund 12,7 m um den Walker geprüft. Ist der nächste Wegabschnitt dafür zu eng und das Ziel höchstens 100 m entfernt, prüft der Mod kurze Umwege um das Hindernis. Er übernimmt nur einen Umweg mit freiem Ausschwenkraum und nativ passierbaren Abschnitten. Das Ziel und die Befehlsschlange bleiben erhalten. Im Engine-Test führt die Route außen um eine acht Meter breite Gebäudegasse. Für engere Zielpunkte, längere Wege und komplexere Hindernisse ist eine eigene Größenvorgabe im Spielplaner weiterhin offen. Der aktuelle Spieltest meldet weiterhin starke Drehwechsel in der Stadt. Für eine besser integrierte Walkereinheit müssen Wegbreite, Drehbewegung und der übernommene Gebäudeschaden beim Rammen getrennt geprüft werden.

Seit v0.31.30 kann ein Vorderfuß bei einem geraden Vorwärtsbefehl ein zerstörbares Wandstück bis rund 3,6 m Höhe niederstampfen. Der Mod sucht im Bereich des nächsten Tritts. Der Fuß hebt an, greift nach vorn und löst beim Absenken Defilades Rammschaden aus. Die native Zerstörung öffnet die Stelle für die Navigation. Der Engine-Test bestätigte den Durchbruch, den erhaltenen Fahrbefehl sowie intakte feste und seitlich entfernte Hindernisse. Vollständige Straßenkreuzungen und eng stehende Gebäude bleiben ein Matchtest.

**Einordnung nach dem Stadttest.** Der Fußtritt wirkt auf erreichbare, zerstörbare Segmente. Straßenführung und Ausweichdrehungen kommen aus Defilades Leopard-Fahrlogik. Der Gang reagiert auf deren Translation und Drehung. Mehr Gebäudeschaden kann zusätzliche Wandstücke öffnen, ändert aber weder die angenommene Fahrzeugbreite noch den nötigen Platz beim Drehen. Für einen zuverlässigen Walker sind eigene Wegwahl, Ausschwenkbereich und bewegungsbasierte Fußsetzung ein eigenes Arbeitspaket. Große Modelle und eigene Einheiten bleiben machbar, wenn ihre Bewegungsregeln zur Spielwelt passen. Die Lambda nutzt dafür einen eigenen Flug über dem Bodennetz.

Für die Demo vereinfacht v0.31.32 die physischen Fußkollisionen des Walkers auf maximal 4 m Breite pro Fuß. Der Engine-Test zeigt einen freien mittleren Durchgang für eine Infanterie-Kapsel am stehenden Walker. Der direkte Kontakt mit einem Fuß blockiert weiterhin. Wandtritt, Baumkontakt und der konservative Ausschwenkbereich basieren auf dem sichtbaren Fußabdruck. Defilades Infanterie-Routenplanung entscheidet weiterhin, ob Trupps diesen Durchgang im Gefecht nutzen.

## 5. Wann ist ein Profil spielbar?

| Test | Erwartetes Ergebnis |
|---|---|
| Platzierung | Das Objekt erscheint an der gewählten Stelle, korrekt ausgerichtet und genau einmal. |
| Steuerung | Eigene und native Fahrzeuge sind parallel vorhanden. Auswahl, Fahrt, Stopp und Zielbefehl greifen auf die richtige Einheit. |
| Physik und Wegfindung | Das Profil passt durch einen ausreichend breiten Durchgang und sucht bei zu wenig Platz einen Umweg. Einen freigewordenen Pfad neu planen. Treffer am Rumpf und Durchschuss unter dem Bauch prüfen. |
| Transport | Plätze werden korrekt gezählt. Der Trupp bleibt während der Fahrt an Bord und kann am Ziel aussteigen. Ein blockierter Einstieg ist nachvollziehbar. |
| Produktion | Kaufen, warten, abliefern oder stornieren. Ein Auftrag erzeugt genau eine Einheit. Helipad auf freie Auslieferungsfläche prüfen. Bei Bodenfahrzeugen Tor, Ausfahrt und Rally-Punkt testen. |
| Leistung | Identische Szene und Kamera mit einem und mehreren Fahrzeugen bei 1× und 4×. Lange Einzelbilder und Abstürze erfassen. Effekte am Schuss und Einschlag getrennt messen. Häufige Lasereffekte und Lichter bei Bedarf wiederverwenden. |
| Laden und Netzwerk | Kartenwechsel und Reload in Solo zuerst. Replay, Host/Client, stabile Objekt-IDs und Synchronisation sind weitere Freigabetests. |

## Code-Anker im Projekt

Unter `archive/demo/mods/` liegen die bestehenden Referenzen.

- `DefiladeSE/core/DefiladeAPI.gd` für `load_gltf()`, `get_game()` und `get_vehicles()`.
- `stormtrooper_helmet/main.gd` für `placement_point()`, `spawn_rts_vehicle()`, `attach_leopard_walker()` und die Modellbefestigung.
- `stormtrooper_helmet/walker_gait.gd`, `walker_collision.gd`, `walker_cannon.gd` und `walker_badge.gd` für Lauf, Kollisionsformen, Baumkontakt, Schussdarstellung und HUD.
- `stormtrooper_helmet/lambda_shuttle.gd`, `lambda_vehicle.gd`, `lambda_bay.gd` und `lambda_hud.gd` für Modellmaß, Landeplatz, Einheit, Transportplätze und Auswahlkarte der Lambda.
- `stormtrooper_helmet/runtime/lambda_production.gd` für bezahlte Helipad-Aufträge, Slotzählung und die beiden Varianten. `runtime/lambda_shop.gd` ergänzt Defilades Fahrzeugreiter und aktualisiert die Karte beim Wechsel des Reiters.
- `welt_theme/snow_wreck.gd` und `park_holotable.gd` für die bestehenden Arena-Ersetzungen.
- `asset_exporter/export/game_methods.json` für die im Spiel beobachteten Spawn- und Transportmethoden. `work/custom-vehicle-probe/probe.log` dokumentiert den isolierten Test der abgeleiteten Klasse.

**Nächste Schritte.** Die Lambda mit einem vollständigen Trupp über dicht bebautes Gebiet fliegen und auf freiem Boden landen lassen. Die Typanzeige und Statistik der eigenständigen Variante prüfen. Den nativen Auftragskatalog für eigene IDs erst mit einer geeigneten Typregistrierung wieder aufnehmen. Rückkehr und Reparatur am Helipad als eigenes Verhalten erproben. Für den AT‑AT steht vor weiteren Stadtanpassungen die Entscheidung für eine eigene Boden-Navigation an.
