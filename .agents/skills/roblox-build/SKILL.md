---
name: roblox-build
description: Implement or review Roblox gameplay, Luau scripts, HUDs, and Rojo mappings in AI Game Studio. Use for changes to the game and its local Studio build.
---

# Roblox-Spiel bauen

- Lies den aktuellen Projektstand und die passende Spielquelle. Nutze bei Lava Runner das Release-Overlay und die vorhandenen Round- und Touch-Ereignisse. Prüfe, ob eine Änderung allein im Server, im Client oder in beiden nötig ist.
- Lass der vorhandenen Studio-Map ihre Objekte. Baue eine separate `.rbxlx` mit `release/build_place.py` oder synchronisiere `release.project.json` mit Rojo in eine Kopie.
- Prüfe Luau mit `luau-compile --null` und lasse betroffene Spielabläufe danach in Studio laufen. Plane bei neuen UI-Elementen die verfügbare Fläche in Desktop- und Handy-Ansicht ein.
- Studio-MCP bietet `search_game_tree`, `script_read`, `multi_edit` und `execute_luau`. Wähle das beabsichtigte Studio-Fenster und den passenden Modus, etwa Edit, Server oder Client.
- Verwende eigene oder freigegebene Assets. Versionskontrolle enthält Quellcode und Konfiguration. Die lokale Ausgangsmap bleibt beim Eigentümer.

Die Befehle stehen in [Roblox-Workflow](../../../docs/ROBLOX_WORKFLOW.md).
