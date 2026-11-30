# Roblox entwickeln, testen und veröffentlichen

## Werkzeuge im Projekt

| Bedarf | Werkzeug | Verwendung |
| --- | --- | --- |
| Spielwelt, Geräteansicht, Veröffentlichung | Roblox Studio | Lokale Spielkopie öffnen, Play und Geräte-Simulation nutzen. |
| Agent im Studio | Offizieller Roblox Studio MCP | Assistant → MCP Servers → Studio als Server aktivieren. Die passende Schnellverbindung auswählen. Für Clients mit JSON-Konfiguration gibt es [`tools/studio-mcp.macos.json`](../tools/studio-mcp.macos.json). `list_roblox_studios` zeigt verbundene Fenster. |
| Quellcode mit Studio verbinden | Rojo 7.7.1 | `rokit install` im Repo lädt die registrierte Version. `release.project.json` beschreibt das Skript-Overlay für eine bestehende Welt. |
| Luau prüfen | Luau CLI | `luau-compile --null` prüft Luau-Syntax. Die Roblox-Laufzeit prüfen wir danach in Studio. |
| Spielbare Datei reproduzieren | `release/build_place.py` | Verwendet die lokale Lava-Runner-Welt als Vorlage und schreibt eine separate `.rbxlx`. |
| Spielrunde prüfen | `release/studio_playtest.py` | Startet eine temporäre Kopie in Studio und prüft Spielfluss und Ergebnis mit automatisierten Eingaben. |

[Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp) · [Studio-CLI](https://create.roblox.com/docs/studio/cli) · [Rojo 7.7.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.7.1) · [Rokit](https://github.com/rojo-rbx/rokit) · [Luau CLI](https://github.com/luau-lang/luau/releases)

## Skills für Agenten

Im Repo liegen **`roblox-build`**, **`roblox-playtest`** und **`roblox-release`** unter `.agents/skills`. Für Roblox Studio selbst bietet Assistant eigene geprüfte Skills. Für dieses Projekt sind `rbx-docs-search`, `rbx-debug`, `rbx-device-simulator-lua`, `rbx-unit-test` und `rbx-perf-profiling` am nützlichsten. `rbx-scene-analysis` hilft bei Asset- und Szenenprüfungen. Bei konkreten Fragen zu Einstieg und Bindung hilft der Audit-Modus von `rbx-instrument-analytics`. [Roblox Assistant Skills](https://create.roblox.com/docs/assistant/skills)

Das Community-Paket `roblox-suite` deckt Luau, Rojo und weitere Roblox-Themen ab. Für die aktuelle Map genügen die offiziellen Studio-Skills, die drei Anleitungen im Repo und das gepinnte Rojo. Wally ist erst bei Luau-Abhängigkeiten sinnvoll. [Community-Paket](https://github.com/nonlooped/roblox-suite) · [Wally](https://github.com/UpliftGames/wally)

## Lava Runner lokal bauen und prüfen

Die [Studio-Dateien V2 bis V5](../games/roblox/lava-tower/runner-v2/places) lassen sich direkt in Roblox Studio öffnen. Zum reproduzierbaren Bau dient die versionierte V2-Spielkopie als Eingabe. Die folgenden Befehle laufen vom Repo-Wurzelverzeichnis aus.

```sh
runner=games/roblox/lava-tower/runner-v2
python3 "$runner/release/build_place.py" "$runner/places/Lava-Runner-V2.rbxlx" build/Lava-Runner-V5.rbxlx
luau-compile --null "$runner"/src/shared/*.luau "$runner"/release/*.luau
python3 "$runner/release/studio_playtest.py" build/Lava-Runner-V5.rbxlx
python3 "$runner/release/studio_playtest.py" build/Lava-Runner-V5.rbxlx --bonus
python3 "$runner/release/studio_playtest.py" build/Lava-Runner-V5.rbxlx --players 2
```

Der Einzeltest verwendet Tastatureingaben für alle drei Übungen und den kompletten Lauf. Er prüft das persönliche Ergebnis und den Neustart nach einem Sturz. Mit `--bonus` nimmt er beide Bonusspuren und prüft zusätzlich die Abrechnung nach einem Manöver, beim direkten Berühren einer Bonusmünze und nach einem Treffer an der Schranke. Der Mehrspielertest positioniert zwei Studio-Avatare gezielt an derselben Münze und nacheinander am Ziel. Eine gemeinsame Runde mit echter Steuerung auf zwei Geräten gehört zur Abnahme.

Die Prüfung von 50 Streckenvarianten steht in [studio_bonus_layouts.luau](../games/roblox/lava-tower/runner-v2/release/studio_bonus_layouts.luau). Starte das Skript in Studio mit `--task RunScript --localPlaceFile` für eine V5-Kopie und `--runScriptFile` für das Prüfsystem. Die Bestätigung im Output lautet `V5_LAYOUTS_PASS`.

Unter Windows akzeptiert der Playtest `--studio` mit dem vollständigen Pfad zur Studio-EXE. Für Rojo `rojo sourcemap "$runner/release.project.json"` ausführen. Anschließend kann `rojo serve "$runner/release.project.json"` mit dem offiziellen Studio-Plugin in einer lokalen Kopie verwendet werden. Die Rojo-Zuordnung enthält Skripte. Die vorhandene Lava-Runner-Map liefert Track, Remotes, Konfiguration und die visuellen Objekte. [Dateibasierte Roblox-Workflows](https://create.roblox.com/docs/projects/file-based-workflows) · [Studio-Testmodi](https://create.roblox.com/docs/studio/testing-modes)

## Vorbereitung für einen Release

1. Den lokalen Build mit Desktop-Steuerung und in der Telefonansicht prüfen. Den Einstieg, Spawn, Spurwechsel, Sprung, Rutschen, Münzen, Niederlage, Ziel, Wiederholung und zwei gleichzeitige Spieler testen. Bestehende Shop- und Inventarfenster gehören zur Geräteprüfung. Prüfen, ob die Sounds für das Ziel-Experience freigeschaltet sind und alle Assets verwendet werden dürfen.
2. Mit Freigabe des Eigentümers einen eigenen, privaten Teststand in Studio anlegen. Speichern und Laden der Spielerwerte im Teststand prüfen. Feedback echter Spieler zum ersten Lauf aufnehmen, bevor öffentliche Sichtbarkeit gewählt wird.
3. Zielgruppe, Titel, Icon, Beschreibung und Inhalte im Creator Dashboard behandeln. Die aktuellen Regeln für 16+ und für Kids/Select unterscheiden sich. Roblox verlangt für 16+ unter anderem einen Alterscheck, ein Konto in gutem Zustand und die passende Angabe im Fragebogen. Für Kids/Select gelten zusätzlich Identitätsprüfung, 2FA, eine Gebühren- oder Aboanforderung und eine Auswertung mit mindestens 100 qualifizierten eindeutigen Plays innerhalb von 60 Tagen. Der Eigentümer entscheidet über das gewünschte Publikum und mögliche Kosten. Stand 30.11.2026. [Veröffentlichen in Roblox](https://create.roblox.com/docs/production/publishing/publish-games-and-places) · [Publikumsregeln](https://create.roblox.com/docs/production/publishing/kids-and-select)
