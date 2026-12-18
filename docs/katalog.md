# Katalog: was es schon gibt

Vor jedem Neubau hier nachsehen. Jeder Eintrag nennt Ort, Herkunft (Demo-Datei) und Status.
`tools/check_catalog.sh` (auch in CI) schlägt fehl, wenn eine Datei aus `sw_core/`, ein Feature-Ordner oder ein Devtool hier fehlt.
Schnelle, schmutzige Experimente gehören nicht ins Repo, sondern in eine private Werkbank (Pfad in `tools/local.env` als `PRIVATE_REPO`).

## Werkzeuge (sw_core / sw_devtools)
| Werkzeug | Ort | Herkunft in der Demo | Status |
| --- | --- | --- | --- |
| Platzieren (Geist, Klick, Esc, Bodenpunkt) | `sw_core/placement.gd` | `stormtrooper_helmet/dev/rohbau_spawn.gd` (beste Fassung; club/tower_spawn, building_editor, fob_meshy sind Varianten) | offen |
| Spiel-Adapter | `sw_core/game_adapter.gd` | direkte `get("…")`/`call("…")` an rund 80 Stellen | fertig |
| Einheiten-Zugriff (Team, Infanterieklasse, Skelett, Modell) | `sw_core/unit_access.gd` | `stormtrooper_helmet/main.gd` `attach_to()` | fertig, Live-Test offen |
| Rückbau-Register (räumt tote Objekte alle 10 s weg) | `sw_core/lifecycle.gd` | in jedem Feature einzeln (`clear`/`restore`) | fertig |
| Fassade pro Mod: Features laden, F9-Schalter, gedrosselter Tick | `sw_core/core.gd` | in jedem Feature einzeln (`register_setting`, Tick-Zähler) | fertig |
| Neue Objekte bis „fertig aufgesetzt“ verfolgen | `sw_core/spawn_watch.gd` | `stormtrooper_helmet/main.gd` `observe()`/`_process()` | fertig, Live-Test offen |
| Live-Prüfung Adapter und Rückbau | `sw_devtools/probes/adapter_probe.gd` | `ea_probe` (nicht im Repo) | fertig, live geprüft; loggt auch Soldaten- und Fahrzeugfelder |
| Zeitraffer F10 (1×/2×/4×, zurück auf 1× am Matchende) | `sw_devtools/tools/time_scale.gd` | – | fertig; F10-Live-Test offen |
| API-Dump | DefiladeSE F9 / `api.dump_game_api()` | – | läuft |
| Welt-Analyse, Exporte | `sw_devtools/` | `asset_exporter` | offen |
| Kampf-, Trupp-, Fahrzeugprobes | `sw_devtools/` | `fight_recorder`, `squad_probe`, `vehicle_probe`, `defilade_logger` | offen |
| Test Range, Kartenwahl | `sw_devtools/` | `test_range`, `map_picker` | offen |

## Features

| Feature | Ort | Herkunft in der Demo | Status |
| --- | --- | --- | --- |
| Hoth-Licht (Umgebung, Nebel, Sonne, Fülllicht) | `sw_world/features/hoth_light/` mit `profile.json` | `welt_theme/main.gd` `mood()` | fertig, live geprüft |
| Trooper-Erkennung (BLUFOR-Soldaten, sobald fertig aufgesetzt) | `sw_units/features/troopers/` | `stormtrooper_helmet/main.gd` `observe()`, `attach_to()` | fertig, Live-Test offen; Optik folgt |

## Wiederverwendbarer Demo-Code (in `archive/demo/mods/`)
Vor einem Neubau zuerst hier nachsehen und das Beste herauslösen.

| Bereich | Dateien |
| --- | --- |
| Dock, Schalter, Menü | `stormtrooper_helmet/runtime/imperial_controls.gd` |
| Bauanimation | `stormtrooper_helmet/runtime/construction_fx.gd` |
| FOB-Umbau, Lieferkisten | `stormtrooper_helmet/runtime/fob_meshy.gd` |
| Beobachtungsturm | `stormtrooper_helmet/runtime/tower_skin.gd` |
| Lambda: Flug, Landung, Passagiere, HUD | `stormtrooper_helmet/lambda_vehicle.gd`, `lambda_bay.gd`, `lambda_shuttle.gd`, `lambda_hud.gd` |
| Lambda-Produktion | `stormtrooper_helmet/runtime/lambda_production.gd`, `runtime/lambda_shop.gd` |
| AT-AT: Gang, Kollision, Kanone, HUD | `stormtrooper_helmet/walker_gait.gd`, `walker_collision.gd`, `walker_cannon.gd`, `walker_badge.gd` |
| Begehbarer Rohbau, Deckung, Dachansicht | `lambda_wreck_building/main.gd` |
| Außenposten, Wracks, Holotisch, Fahnenmasten | `welt_theme/outpost_a.gd`, `snow_wreck.gd`, `park_holotable.gd`, `sentinel_poles.gd` |
| Dev-Registrierung, Spawns | `stormtrooper_helmet/dev/entry.gd`, `dev/placement.gd` |

**Stabile Event-Namen (übernehmen):** `hoth_place_wreck`, `hoth_arm_wreck_placement`, `hoth_buildings_changed`, `hoth_get_buildings_mode`.

**DefiladeSE 1.1.3:** `register_tool_button` und unser eigenes `show_in_dock` gibt es dort nicht mehr. Dev-Buttons laufen über eine Funktion in `sw_core/ui`.

## Assets und Lizenzen (Stand GPT-Übergabe)

**Nachgewiesene Modell-Credits**

| Asset | Herkunft und dokumentierte Lizenz |
|---|---|
| Beweglicher AT-AT `leopard_atat.glb`, Hologramm `park_at_at.glb` und `atat_hoth_wreck.glb` | Basis von **geni_o_o**, Sketchfab **CC BY 4.0**. Mod-Team gruppierte starre Teile neu, skalierte/riggte um, trennte Kinnkanonen und remappte von Jose gelieferte Meshy-PBR-Farbe. Das Hologramm verwendet blaue Materialien und die Laufanimation. Das Wrack ergänzt Absturzpose, Schnitte und Trümmer. AT-AT-Basis und Wrackableitung sind im GLB/den Credits dokumentiert. [Quelle](https://sketchfab.com/3d-models/star-wars-imperial-at-at-walker-animated-f79089e52fb940baa0b4fdddd0cf22a9) |
| AT-ST `atst.glb` | **smithson17**, Sketchfab **CC BY 4.0**. Ingame gedreht, skaliert und Laufanimation ans Tempo gekoppelt. [Quelle](https://sketchfab.com/3d-models/star-wars-at-st-rigged-18164d3b3eb64ea1b8d3dc2ad5f4f9cf) |
| Lambda `lambda_shuttle.glb` | **Quiznos323**, Sketchfab **CC BY-NC-SA 4.0**, direkt in `asset.extras` des eingesetzten GLB bestätigt. Das ist die wichtige Abweichung von den BY-Modellen. Für eine Veröffentlichung mit den NC- und SA-Bedingungen abgleichen. [Modell](https://sketchfab.com/3d-models/imperial-shuttle-lambda-class-t-4a-star-wars-8312856f2c794c569ea6978f2c90bc99) · [Lizenz](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.de) |
| DLT-19 `dlt19.glb` | **HammerWorks**, Sketchfab **CC BY 4.0** laut GLB und Release-Readme. Texturen laut GLB vom Mod-Team. Exakter öffentlicher Asset-Link **unsicher**. |
| Holotisch `park_holotable.glb` | **eemil**, Sketchfab **CC BY 4.0**, GLB und `HOLOTABLE_CREDITS.txt` stimmen überein. Im Spiel skaliert und positioniert. [Quelle](https://sketchfab.com/3d-models/isd-bridge-holotable-starwars-02f07fc213d04accaafc1146af6911b3) |
| Vaporator `moisture_vaporator.glb` | **gazthing**, Sketchfab **CC BY 4.0**, GLB und Credits. In ein Mesh zusammengefasst und auf Laternenhöhe skaliert. [Quelle](https://sketchfab.com/3d-models/star-wars-moisture-vaporator-85db11ecf43140cc923bdd3d33af1f5a) |

**Modelle, Materialstände und Referenzen mit teilweise offenen Rechten**

- **Meshy:** `Meshy_AI_post_imperial_20261212_texture (1).glb` wurde für `post_imperial.glb` eingesetzt. `Meshy_AI_Echoes_on_Hoth_20261212_generate_low_poly.fbx` war der Schneegleiter-Input, `hoth_snowspeeder.glb` liegt im Weltmodul. `Meshy_AI_Frost_Sentinel_20261213_generate.fbx` war die Fahnenersatz-Quelle zu `frost_sentinel.glb`. K-2SO-Dateien `Meshy_AI_K_2SO_20261212_texture.glb` und `Meshy_AI_K_2SO_20261212_animate.glb` waren Inputs, aktive Pfade `k2_seated.glb` und `factory_k2.glb`. Scout Trooper im Manifest als Meshy beschrieben. Pro Datei Meshy-Tarif, Bearbeiter, Rechte der Eingaben und tatsächliche Einzeldatei prüfen. Konkrete Lizenz pro Datei **unsicher**. Meshy unterscheidet laut Hilfe zwischen Free und Paid. [Meshy-Lizenzhinweise](https://help.meshy.ai/en/articles/9992001-can-i-use-meshy-assets-commercially-license-copyright-explained)
- **Turm und FOB:** Turmquelle `Meshy_AI_Hoth_Observation_Tower_20261214_generate_low_poly.fbx`, 28.202 Dreiecke, zuerst nur Normalmap, später eigener Mesh-/Texture-Workflow in `work/turm/`. Spielmodell `tower_imperial.glb`. FOB hat eigene Blender-Entwürfe und `fob_imperial.glb` sowie das ausgerichtete Set `fob_meshy.glb`, mit geplantem helleren Atlas und Schnee an passenden Stellen. Exporter in `work/fob-meshy-0.33.0.backup_0.32.0/export_fob_meshy.py`. Einzelrechte für Inputs, Texturen und Kombinationen **unsicher**.
- **Lambda-Rohdateien:** Downloads `imperial_shuttle_lambda-class_t-4a_-_star_wars.glb` und gleichnamige Kopie mit ` (1)`, etwa 12 MB und 3,4 MB in der Unterhaltung, laut Jose dasselbe Modell. Größere Fassung bevorzugt. Für statische Weltwracks wie `fallen_titan.glb`, `fallen_frostwalker.glb`, `frozen_wreckage.glb` sowie jede Lambda-Wrackableitung die Herkunft separat zurückverfolgen. Der Lizenzvermerk des fliegenden Lambda beweist für sich allein keine jeweilige Wrackdatei-Identität. `rustwing_wreck.glb` enthält Meshy-Postprocessing-Metadaten, Autoren-/Lizenznachweis **unsicher**.
- **Infanterie/Waffen:** `soldier_t0_k0.glb` ist ein Defilade-Referenzexport. `soldier.scn`, `stormtrooper.pck`, `stormtrooper.glb`, Rollenvarianten und `scout_trooper.glb` liegen bei der Infanteriemod. Hochgeladen gab es `StormtrooperSMJoinedRigged.fbx`, `E-11.fbx` und `E-11_textures.rar`. `e11.res` ist der eingesetzte Modellpfad. Konkrete Rechte der Referenz, der Stormtrooper-Varianten und der E-11 **unsicher**. Stormtrooper-FBX · E-11-FBX · E-11-Texturen
- **Weitere aktuelle Modelle:** `kaserne_imperial.glb`, `fabrik_imperial.glb` und cleane/unbaked Varianten, `forschung_imperial.glb`, `helipad_imperial.glb`, `sanitaet_imperial.glb`, `stryker_imperial.glb`, `digger_imperial.glb`, `crimson_starblade.glb`, `arctic_fortress.glb`, `imperator_statue.glb` und `imperial_probe_droid.glb`. Sichtbare Dateien beweisen keine Release-Freigabe. Detailherkunft/Lizenzen **unsicher**, sofern oben nicht belegt.
- **Projekttexturen:** `imperial_grime.png`, `imperial_grime_strong.png`, `imperial_panels.png`, `imperial_panels_soft.png`, `fog_banks.png`, `b52_paint_luftwaffe.png` und mehrere Fassungen. Eigene Familie für Verwitterung/Platten und Bemalung im Projekt. Ursprung je Datei und Freigabe zur Weitergabe **unsicher**. Jose erwähnte einen Discord-Kontakt für PBR-Texturen. Zuordnung einzelner Dateien zu ihm **unsicher**.
- **Eigene Bildreferenzen:** FOB-Original und Blender-Entwurf sowie Ingame-Screen vom 14.12. (u. a. `image(20261214-180959).webp` bis `image(20261214-181629).webp`). Hoth-Dorf-Vorher/Nachher `image(20261213-055021).webp` / `image(20261213-055031).webp`. Hof-Rollback `image(20261213-060211).webp`. Dunkler Bunker als Betonreferenz `image(20261214-210805).webp`. Herkunft Spieler-Screenshot oder Blender-Ansicht wie im Chat beschrieben. Weitergaberechte enthalten ggf. Bestandteile des Spiels, individuelle Lizenz **unsicher**.
- **ChatGPT-Konzeptbilder:** Tageslicht-FOB in RTS-Draufsicht, Stimmungsbild zur blauen Stunde und RTS-Farbvariante mit Anthrazitbeton. Alte Arbeitsdateien `generated_images/exec-0ffd14e5-90ee-454a-a4d9-dea9d519ee33.png`, `exec-0867794b-9fa6-4cbb-ad07-85e1fb15c5c4.png`, `exec-36bea26e-e620-45e2-9475-931eded3164f.png`. Dazu Hoth-Wrack-Konzepte, `Hoth-Wrackvergleich.png`, und `AT-AT-Hoth-Wrack.glb` als eigener modellierter Ableger des CC-BY-Basismodells. Konzeptbilder sind Art Direction. Die Rechte der darin referenzierten Marken und Vorlagen bleiben separat zu klären. FOB im ersten Licht · FOB mit Funkmast · Anthrazitvariante · Bunker-Farbreferenz

> **Für ein öffentliches Repo:** Modelle und Texturen liegen nicht in Git (siehe Entscheidung 0007). Jedes Asset braucht vor einer Veröffentlichung eine geklärte Lizenz. Alles, was oben „unsicher“ ist, wird nicht verteilt.
