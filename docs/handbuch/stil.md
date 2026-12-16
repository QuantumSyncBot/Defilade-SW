# Stil-Leitfaden

Epoche: klassisches Imperium (OT, Rebels, Battlefront), keine Clone-Wars-Republik. Bekannte Designs nicht von Grund auf nachmodellieren. Joses Vorlagen anpassen und eigene imperial-stilige Designs sind in Ordnung.

## Imperiale Gebäude
- Gestapelte, kantige Blöcke mit abgeschrägten Oberkanten und Trapez-Sektionen, schwere geböschte Sockel bis etwa 2,3 m, dichtes unregelmäßiges Fugenraster.
- Trapezförmige Fensterschlitze, vorkragende Leitstände mit schräger Unterseite, Lüftungsgitter, Rundluken, wenig Greebles.
- Jedes Gebäude hat oben ein **Erkennungsmerkmal**, zum Beispiel Antennenturm mit Schüssel (Fabrik) oder Radarkuppel (Forschung).
- Fast monochrom Imperialgrau, dunkel genug für die Schneeszene. Dunkle Fensterbänder, sehr sparsame kleine Lichter (rot und weiß), keine langen Glühstreifen.
- Leichter Schnee nur auf Flächen mit Normal.z > 0,92, Dreck unten (Vertex-Color-Verlauf 0,55 → 1,0 bis 2,4 m).
- **Nicht:** gelb-schwarze Warnstreifen, klobige Platten über Toren und Türen, Rot am Turmrumpf.
- Am Boden bis etwa 2,5 m entspricht die Form dem Original (Kollision). Überhänge oben sind in Ordnung.

## Zivile Hoth-Kolonie
- Sandgraue Flachdächer mit Schneefeldern, dunkle Sockel, dezente eisblaue oder bernsteinfarbene Fenster.
- Die Unterschiede zwischen zivil und imperial müssen aus der RTS-Kamera lesbar sein.

## Fahrzeuge (Annahme, nicht final bestätigt)
- Imperialgrau statt Weiß-Rot, kantig und keilförmig, Paneelfugen, kaum Markierungen.

## Joses Feedback (aus den GPT-Chats)

- **FOB-Konzept.** Der Aufbau der hellen RTS-Ansicht und die übrigen Details waren gut. Beton einen Schritt in Richtung kühles Anthrazit, damit Schnee an Kanten und Mauersockeln stärker herauskommt. Das Bunkerbild ist eine Farbreferenz. Kameraposition, Grundriss, Banner, Mast und Licht sollen sitzen wie vorher.
- **Hoth-Kolonie.** Häuser und Scheunen zunächst gemeinsam aus den beiden Referenz-Artworks entwickeln. Beim gezeigten imperialen Hof den zivilen Anstrich rückgängig machen.
- **Imperialer Hangar und Torbau.** Zu senkrechte Wände, zu flache Tor-Nische, problematische Dach-/Doppelkante, störende oder fehlende Aufbauten, Seitenrohre, Banner/Antennen und verdeckte Fenster wurden in Iterationen bemängelt. Variante 2 ging in Richtung geneigte Wände, tiefe Metalllaibung und gebogene Seitenrohre. In dieser Variante wurden Banner entfernt, in anderen Anlagen/Versionen tauchen sie wieder auf. Eine allgemeine Bannerregel wäre **unsicher**.
- **Bunker und Turm.** Beim Bunker Wappen/Kreise leuchten lassen, störende Leiter raus, Korridor von oben sichtbar machen, falls besetzt. Beim Turm hingegen Zugang durchs Tor und innen hoch, Fenster als Optik mit eigenen Stellplätzen dahinter. Bewegungen oben müssen ruhig aussehen. Lichter bündig, Rumpf anthrazit und ohne rote Bemalung. Beim Turm möglichst Teile des gelieferten Modells weiterverwenden.
- **Wracks und Park.** BMP-/Panzer-/AT-ST-artige Wracks kamen gut an. Schneegleiter im Schnee lesbarer und abgestürzte Modelle als Unfall mit Spuren/Trümmern erzählen. Für die damalige AT-AT-Iteration war ausdrücklich nur ein Konzept auf Basis des vorhandenen Modells gewünscht. Die spätere Spielerfassung enthält ein platzierbares AT-AT-Wrack. Den AT-AT über dem Holotisch optisch mittig setzen.
- **AT-AT.** Fußgleiten reduzieren, längere Schritte und klare Bodenkontaktphase, Knie nur vorwärts knicken. Doppeleffekt an der Hauptkanone, schnellere obere MG-Pulse, kein geerbter MG-Rauch, sichtbarer und „Star-Wars-iger“ Einschlag. Walker-Silhouette im HUD. Der überschwere Walker durfte plausibel Bäume/Wände bewegen, eine verlässliche Fahrt bleibt wichtiger als spektakulärer Schaden.
- **Lambda.** Originalmaß, ruhiges Schweben ohne Idle-Drift, zügiger Flug, weiche Beschleunigung/Bremsung, eigene Landefunktion und Shift-Wegpunkte ohne Zwischenlandungen. Standard- und eigenständige Variante vergleichbar machen. Boarding soll sich wie im Grundspiel anfühlen.
- **Infanterie.** Weiße Standardrüstung gut als Basis. Sichtbare originale Taschen/Ausrüstung hinter der Imperial-Haut waren störend. Die unterschiedlichen Rollen über erkennbare Rüstung/Waffen zeigen. Wookiee-Sniper war ein Vorschlag, keine freigegebene Rolle.
- **Arbeitsweise.** Kurze Aufträge und kurze Übergaben, Tokens sparen, gezielte Tests, wichtige Erkenntnisse im Blueprint halten. Übliche Spielfunktion von Dev-Proben trennen. Früher Kommentar „keine unnötigen Tests“ gehört zu dieser Präferenz. Fehlermeldung mit Uhrzeit, Version, Seed und normalem Einstieg nachstellen, bevor eine Probe mit künstlichem Spielzustand als gelöst gemeldet wird.

## Weitere Festlegungen aus den GPT-Chats
- **BLUFOR = Imperium.** Rifleman als weißer Stormtrooper mit E-11, MG mit DLT-19. Die Rolle im Spiel soll erkennbar bleiben. Wookiee als Sniper war eine Idee. Im zuletzt gelesenen Mod-Manifest sind Marksmen bereits als Meshy Scout Trooper beschrieben. Eine finale Zuordnung für alle Rollen ist **unsicher**.
- **Zivil und imperial.** Zivile Hoth-Kolonie mit sandgrauen Flachdächern, Schneefeldern auf den Dächern, dunklen Sockeln und dezenten eisblauen oder bernsteinfarbenen Fenstern. Imperiale Anlagen bleiben kühl und dunkel, mit trapezförmigen Panzerflächen, flachen gestuften Dächern, Fugen, Lüftern, Leitungen und weißen Lichtschlitzen. Rot gezielt für Banner oder Positionslichter. Der Beobachtungsturm bekam auf Wunsch kein Rot am Rumpf. Diese Unterschiede machen zivile Bauten, militärische Anlagen und Schnee aus der RTS-Kamera lesbar.
- **Imperiale Höfe.** Hangar und zweites Gebäude am Hof des Screenshots sollten nach dem allgemeinen Dorf-Farbwechsel wieder die frühere kühle Optik bekommen. Zuordnung im Demo-Fix über den imperial umgebauten Hangar und das nächstgelegene geeignete Haupthaus ohne Dorf-Türanker.
- **FOB/HQ.** Originalgrundriss, niedrige modulare Wälle, freie Zugänge, niedriger überdachter Führungs-/Lagerplatz in der Mitte, separater hoher Funkmast, wenige Kisten/Fässer, ein schmales rotes Banner. Eigenständiges Design anhand des Blender-Entwurfs, Originalmodells und Ingame-Screens. Beim letzten Concept-Pass nur den sichtbaren Beton kühler und etwas dunkler machen, damit sich Schnee und Verwehungen abheben. Der abgebildete Bunker lieferte eine Farbidee. Für das Lager im Spiel bleiben Anordnung und Versorgungselemente an den Originalpositionen.
- **Art-Pipeline.** GLB als Spielübergabe, 1 m je Einheit, +Y oben, +Z als gewünschte Modell-Vorderseite und Ursprung mittig am Boden. Das native Fahrzeug kann eine andere Vorwärtsachse verwenden. Üblich sind 1K–2K-PBR-Texturen, glTF-Kanäle AO in R, Roughness in G, Metallic in B, Normal und Emission separat. Für RTS zuerst Silhouette und Kontrast prüfen, danach Nahdetails. Beim Turm wollte Jose vorhandene Meshy-Teile schneiden und strecken.
- **Standardsoldat.** Originalexport `soldier_t0_k0.glb` als Maß- und Rigvorlage. Körper und Ausrüstung in Ruhepose anpassen, Gewichte an das Originalrig übertragen und korrigieren, Knochen erhalten, mit Armature und Texturen als GLB ausgeben. Waffenhaltung und Laufen, Hocken, Liegen früh im Spiel prüfen. Teile wie alte Taschen separat identifizieren.
- **Lambda in zwei Modi.** *Black Hawk* nutzt die native Produktionskette und übernimmt nach der Auslieferung das Shuttlemodell. *Independent* ist das modseitige Fluggerät mit eigener Steuerung, Landeprüfung und Passagieren. Beide bleiben wählbar. Freier Extras-Spawn ist eine eigene Bedienung neben einem bezahlten Auftrag. Bezahlte Aufträge bevorzugen das ausgewählte freie BLUFOR-Helipad und sonst einen geeigneten freien Platz. Reservierungen müssen auch bei gemischten Lambda- und nativen Aufträgen berücksichtigt werden.
