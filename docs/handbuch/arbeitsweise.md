# Arbeitsweise

## Mit Jose
- Deutsch, kurze Updates, wenig Tokens, ehrliche Einschätzungen, nichts schönreden.
- Bei größeren Änderungen erst kurz planen. Eine Änderung pro Thema, bei der Übergabe Modul, Version und Prüfstand nennen.
- Einen gemeldeten Fehler mit Uhrzeit, Version, Seed und normalem Einstieg nachstellen, bevor er als gelöst gilt.
- Die Optik beurteilt Jose im Spiel, oft mit Vorher/Nachher bei Mod an und aus.

## Prüfstufen (immer getrennt angeben)
1. **Syntax/Laden:** headless mit Godot (siehe `AGENTS.md`).
2. **Engine-Test:** headless mit echten Spielklassen und Testfiguren.
3. **Live:** Jose in einer echten Partie. Erst das ist „im Spiel bestätigt“.

## Testablauf im Spiel
- Spiel mit Cmd+Q beenden, neu starten, im Log die geladene Version prüfen.
- Nach dem Aufstellen der Truppen messen, nicht direkt nach Matchbeginn.
- Am Ende einen Kartenwechsel machen und Mod aus/an prüfen: Es dürfen keine Reste bleiben und nichts doppelt existieren.
- Leistung: gleicher Seed, gleiche Kamera, 1× und 4×, mit Mod an und aus. Lange Einzelframes erfassen, nicht nur FPS-Mittelwerte.

## Dev-Werkzeuge
- Alles, was nur dem Testen dient, liegt in `sw_devtools` und ist im Gameplay nicht nötig.
- Neue Werkzeuge leiten sich vom Bestand ab (siehe Katalog). Das Platzieren hat in der Demo fünf Versionen gekostet, weil `rohbau_spawn.gd` übersehen wurde.
