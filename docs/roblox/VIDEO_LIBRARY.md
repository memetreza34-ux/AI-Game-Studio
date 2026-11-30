# Videothek für Roblox-Entwicklung

Stand 30. November 2026. Für alle 37 Videos wurden passende Stellen in den veröffentlichten Creator-Hub-Transkripten oder in YouTube-Untertiteln geprüft. Die rechte Spalte beschreibt eine Anwendung für unsere Projekte. Plattformregeln und aktuelle API-Namen stehen im [Handbuch](PLAYBOOK.md) bei der jeweiligen Dokumentation. [Offizieller Transkriptindex](https://create.roblox.com/docs/videos)

## Spielidee und Einstieg

| Video | Was wir daraus übernehmen |
| --- | --- |
| [Good Game Design on Roblox · 0:15](https://www.youtube.com/watch?v=EvikDSBtaCc&t=15s) | Spielidee, Spielschleife, Wiederspielwert und Erlösmodell als getrennte Entwurfsfragen behandeln. |
| [Core Loops · 0:59](https://www.youtube.com/watch?v=gkFKF9A-snY&t=59s) | Eine wiederkehrende Handlung, ein Rundenziel und einen Grund für die nächste Runde definieren. |
| [Prototyping · 0:20](https://www.youtube.com/watch?v=wN4-AERPU9g&t=20s) | Die riskanteste Spielidee zuerst in einem Wegwerfprototyp ausprobieren. |
| [Studio Prototyping · 0:23](https://www.youtube.com/watch?v=Q4Cec876KLU&t=23s) | Mit Platzhaltern spielen und den Prototyp teilen, um früh Rückmeldung zur Bewegung zu bekommen. |
| [Onboarding Essentials · 1:44](https://www.youtube.com/watch?v=XfxbdKtSbOI&t=104s) | Den ersten erfolgreichen Moment bestimmen und beobachten, wie viele Neulinge ihn erreichen. |
| [Onboarding Techniques · 0:44](https://www.youtube.com/watch?v=dXqZC4x2Vn8&t=44s) | Pfeile und Umgebungszeichen kombinieren. Erklärungen erst an der Aktion einblenden und bei Bedarf wiederholen. |
| [Roblox’ Koop-Vorlage · 1:24](https://www.youtube.com/watch?v=2XP882xARSQ&t=84s) | Eine gemeinsame Aufgabe mit direkter Rückmeldung entwerfen und mit zwei Personen ausprobieren. |
| [Ein kleines Roblox-Team aus Sicht des Bungie-Mitgründers · 1:40](https://www.youtube.com/watch?v=Zn9u4sTNTag&t=100s) | Den Umfang so wählen, dass ein kleines Team eine vollständige Version bauen und mit echten Spielern verbessern kann. |

## Strecke, Kamera und Welt

| Video | Was wir daraus übernehmen |
| --- | --- |
| [Drei-Spuren-Level · 1:50](https://www.youtube.com/watch?v=fGaiAvh7Q-4&t=110s) | Sichtlinien und Entscheidungspunkte zuerst aufzeichnen. Die Methode lässt sich von der gezeigten Arena auf einen Runner übertragen. |
| [Drei-Spuren-Level · Gestaltung ab 0:50](https://www.youtube.com/watch?v=-Q9mg1hyqMY&t=50s) | Bereiche visuell unterscheidbar machen. Die Gestaltung bringt Orientierung und lässt wichtige Silhouetten sichtbar. |
| [Intro to World Building · 4:23](https://www.youtube.com/watch?v=SgPU84AqpkY&t=263s) | Die Welt mit wenigen wiederverwendbaren Bauteilen blocken, bevor Details hinzukommen. |
| [Beleuchtung und Terrain · 0:21](https://www.youtube.com/watch?v=XgkmKxyRuWE&t=21s) | Die Lichtstimmung vor der Detailarbeit wählen und prüfen, ob Hindernisse in dunklen Abschnitten lesbar bleiben. |
| [Prozedurale Modelle · 2:10](https://www.youtube.com/watch?v=gu1iPJmyMgA&t=130s) | Wiederkehrende Deko als parametrisierbare Bauteile behandeln und Spielmaße separat kontrollieren. |
| [Regeneffekte auf Roblox · 1:12](https://www.youtube.com/watch?v=awH9TlwM6d4&t=72s) | Bildschirm-Overlay, handgebaute Effekte und dynamische Partikel vorab abwägen. Bei einem Runner steht der Blick auf die Strecke im Vordergrund. |
| [Eigene Kamera · 1:40](https://www.youtube.com/watch?v=qx7T7EDPqPA&t=100s) | Kameramodus und dessen Aktivierung klar trennen. Nach einem Lauf die normale Kamera zuverlässig wiederherstellen. |
| [3D-Modelle in Studio bearbeiten · 1:47](https://www.youtube.com/watch?v=uElRpN1ZQ-4&t=107s) | Für einfache Geometrieänderungen zuerst Studio prüfen. Nach Änderungen Renderform und Kollision getrennt beurteilen. |

## Oberfläche, Eingaben und Geräte

| Video | Was wir daraus übernehmen |
| --- | --- |
| [UI/UX Essentials · 9:34](https://www.youtube.com/watch?v=lOOvOIJoMi4&t=574s) | Vom Ziel des Spielers ausgehen. Im Lauf nur Anzeigen behalten, die bei einer Entscheidung helfen. |
| [Mobile UI/UX mit Roblox-Entwicklern · 5:25](https://www.youtube.com/watch?v=BsyU-SJ9L-c&t=325s) | Daumenbereiche und Displaygrößen am Gerät prüfen und Steuerelemente in echten Spielsituationen beobachten. |
| [Input Action System · 2:38](https://www.youtube.com/watch?v=Fg-Ksoa7b-s&t=158s) | Aktionen wie Springen oder Spurwechsel definieren. Tastatur, Touch und Controller binden an dieselbe Spiellogik an. |
| [Hardware Testing Guide · 0:42](https://www.youtube.com/watch?v=m6zSJpk6neU&t=42s) | Neben Studio-Emulation ein echtes schwächeres Gerät verwenden. Die Bildzeit auch nach mehreren Minuten messen. |

## Luau, Mehrspieler und Performance

| Video | Was wir daraus übernehmen |
| --- | --- |
| [Client-Server-Architektur · 3:11](https://www.youtube.com/watch?v=ougjxNrDvQo&t=191s) | Visuelle Rückmeldung auf dem Client, Spielerwerte und bestätigte Interaktionen beim Server. |
| [Server Authority erklärt · 1:28](https://www.youtube.com/watch?v=hb14MxhZiOU&t=88s) | Serverbestätigung und clientseitige Vorhersage getrennt verstehen. Unter Verzögerung testen. |
| [Server Authority praktisch · 4:34](https://www.youtube.com/watch?v=-DJy_CfK2Vk&t=274s) | Münzen in einem kleinen Test-Place erproben und bei einer späteren Migration Mehrfachbelohnungen gezielt testen. |
| [Zustandsautomaten in Luau · 1:14](https://www.youtube.com/watch?v=nlVpAZEkxgo&t=74s) | Rundenübergänge eindeutig machen, damit Start, Ziel oder Niederlage jeweils nur einmal verarbeitet werden. |
| [Level of Detail · 1:44](https://www.youtube.com/watch?v=Wwj8EkMWFhI&t=104s) | Bei entfernten Dekorationen Detailstufen prüfen. Visuelle und messbare Auswirkungen auf schwächeren Geräten vergleichen. |
| [Creator Store · 0:35](https://www.youtube.com/watch?v=NAwQr9sTy74&t=35s) | Bei einem Asset die technischen Angaben zu Polygonen, Skripten und Audio prüfen. Herkunft und Nutzungsrechte festhalten. |

## KI, Werkzeuge und Arbeit im Repo

| Video | Was wir daraus übernehmen |
| --- | --- |
| [Mit KI und Studio-MCP programmieren · 1:44](https://www.youtube.com/watch?v=v8r1d80DxOY&t=104s) | Vor Änderungen die Richtung der Skriptsynchronisation klären und genau denselben Stand in Studio starten. |
| [Ein Roblox-Spiel mit KI bauen · 2:44](https://www.youtube.com/watch?v=XsY8xhluuZM&t=164s) | Den Agenten mit einer überprüfbaren Spielmechanik beauftragen. Spieldesign und Spieltest bleiben eigene Arbeitsschritte. |
| [Roblox-Team zu Assistant und MCP · 3:16](https://www.youtube.com/watch?v=4jd-Yo-hFow&t=196s) | Dem Agenten konkrete Interaktionen zum Testen geben und die Ausgabe nach dem Lauf ansehen. |
| [Next-gen Workflows · 1:21](https://www.youtube.com/watch?v=ZlXA6QwJrHM&t=81s) | Wiederholbare, konfigurierbare Bauteile als Werkzeuge für Levelbau behandeln. Steuerung und Trefferflächen separat prüfen. |

## Release, Reichweite und Einnahmen

| Video | Was wir daraus übernehmen |
| --- | --- |
| [Discovery-Q&A · 8:37](https://www.youtube.com/watch?v=B3R1ybI3yzs&t=517s) | Vor mehr Reichweite die ersten Spielminuten und Rückkehr verbessern. Acquisition und Engagement getrennt messen. |
| [Home Recommendations & Ads · 2:57](https://www.youtube.com/watch?v=tUz_OekIIiU&t=177s) | Prüfen, ob Besucher nach der Spielseite tatsächlich spielen. Das ist eine andere Frage als die spätere Rückkehr. |
| [Gameplay-Vorschauen · 1:51](https://www.youtube.com/watch?v=ag569uHM96E&t=111s) | Einen echten Spielmoment aufnehmen, der Bewegung und Ziel unmittelbar erkennbar macht. |
| [Configs und Experimente · 1:03](https://www.youtube.com/watch?v=-CdXP025MvU&t=63s) | Werte konfigurierbar machen und bei ausreichenden Daten eine Variante gegen eine andere testen. |
| [Rewarded Video Ads · 2:17](https://www.youtube.com/watch?v=R6HbXwyuHzY&t=137s) | Falls Werbung später sinnvoll wird, den Nutzen vorab klar benennen und den Kernablauf freiwillig werbefrei spielbar lassen. |
| [Ads Manager · 2:54](https://www.youtube.com/watch?v=5HcH-9E7USc&t=174s) | Eine Kampagne mit einem konkreten Ziel, Kostenrahmen und Auswertung planen. |
| [Roblox-Entwickler-Q&A zur Monetarisierung · 10:13](https://www.youtube.com/watch?v=vQNJztcS2AI&t=613s) | Vor einem Verkauf fragen, welchen nachvollziehbaren Nutzen ein Angebot für den Spieler hat. Aktuelle Regeln im Creator Hub prüfen. |
