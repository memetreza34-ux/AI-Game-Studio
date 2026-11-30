# Eigene Spieltests und Designbeobachtungen

Beobachtungen vom 30. November 2026. Die öffentlichen Spiele wurden im Browser angespielt. Bei Lava Runner stammt der Befund aus dem lokalen Roblox-Studio-Lauf. Die kurzen Tests helfen, konkrete Designentscheidungen zu treffen.

| Spiel | Gespielter Abschnitt | Beobachtung | Übertrag auf eigene Spiele |
| --- | --- | --- | --- |
| [Celeste Classic](https://maddymakesgamesinc.itch.io/celesteclassic) | Startbildschirm und erste Sprungstelle im PICO-8-Spiel. Mit der Tastatur über den Absatz gesprungen und an den Stacheln gelandet. | Der Bildschirm zeigte die Stacheln schon vor dem Sprung. Nach dem Fehler erschien die Figur wieder am Anfang des Abschnitts. Die nächste Eingabe war ohne Menü möglich. | Die Ursache eines Fehlers vor dem Kontakt erkennbar machen. Nach einem Fehlversuch dieselbe Aufgabe schnell wieder anbieten. |
| [2048](https://play2048.co/) | Zwölf Richtungseingaben im normalen Spiel. Die sichtbare Punkteanzeige stieg von 0 auf 60. | Eine Verschiebung verändert das ganze Spielfeld. Zusammengeführte Felder ändern die Zahl und liefern direkt Punkte. Das Tutorial wird angeboten, während ein direkter Einstieg möglich ist. | Wichtiges Feedback am Spielobjekt und im Ergebnis anzeigen. Den Kernablauf für Spieler, die schon wissen, was sie tun, direkt erreichbar halten. |
| [A Dark Room](https://adarkroom.doublespeakgames.com/) | Audioauswahl geschlossen, das Feuer entzündet und die neue Raumansicht geprüft. | Aus einer einzigen anfangs sichtbaren Aktion entstand der Zustand „A Firelit Room“. Die Anzeige meldete das brennende Feuer und bot als nächste Aktion das Nachlegen an. | Die erste Aktion verständlich machen und die nächste Handlung erst anbieten, wenn der Spieler ihren Kontext kennt. |
| Lava Runner V3 | Lokaler Roblox-Studio-Lauf mit simulierter Tastatur. Ziel erreicht, 51 Streckenmünzen, 560 Studs, Ergebnis und nächste Streckenvariante bestätigt. | Die Münzspur gibt in Bewegung eine Richtung vor. Der Fortschritt und das persönliche Ergebnis machen das Ziel sichtbar. Die drei Browserbeispiele geben Ideen für einen klareren ersten Fehlversuch und schnellere Wiederholung. | In V4 prüfen, ob Neulinge beim ersten Lauf ohne Erklärung ausweichen, springen und rutschen können. Das Ergebnis kurz zeigen und den nächsten Start ankündigen. |

## Nächster Vergleich für Lava Runner

1. Fünf neue Personen jeweils einen ersten Lauf spielen lassen. Mindestens einen Lauf auf einem echten Handy beobachten.
2. Pro Person die erste gelungene Bewegung, das erste missverstandene Hindernis und die Entscheidung über einen zweiten Lauf festhalten.
3. Wiederholungszeiten und Rückmeldung nach einem Fehler mit dem unveränderten Startabschnitt vergleichen. Für jede Änderung Build, Gerät und Seed notieren.

Für das gemeinsame Testprotokoll siehe [Roblox-Handbuch](../roblox/PLAYBOOK.md#vorlage-für-den-nächsten-playtest).
