---
name: roblox-playtest
description: Test Roblox play sessions, HUD behavior, controls, round resets, device layouts, or multiplayer in this repository. Use when reproducing bugs or validating a build in Roblox Studio.
---

# Roblox in Studio testen

- Teste die gebaute lokale Spielkopie. Der Lava-Runner-Test in `release/studio_playtest.py` verbindet Spurwechsel per Eingabesimulation mit Münzen, persönlichem Ergebnis, Ziel und nächster Runde.
- Prüfe für Fehler in Server und Client den tatsächlichen Spielzustand und die Ausgabe. Studio-MCP kann Play starten, Eingaben auslösen, Screenshots aufnehmen und die Konsole lesen.
- Nutze `rbx-debug` für reproduzierbare Luau-Fehler, `rbx-device-simulator-lua` für UI-Ansichten und `rbx-perf-profiling` bei gemessenen Rucklern. Halte kurz fest, welches Gerät und welcher Ablauf geprüft wurden.
- Bei Mehrspielerlogik teste mindestens zwei Spieler in einer Runde. Ein erfolgreicher Einzeltest belegt den Einzelspieler-Ablauf.

Die Befehle und Testabdeckung stehen in [Roblox-Workflow](../../../docs/ROBLOX_WORKFLOW.md).
