# Lava Runner – Spielplan für die erste Version

Stand 30. November 2026. Grundlage sind die vorhandene Roblox-Welt, die V3-Spieltests und das [Roblox-Handbuch](https://github.com/memetreza34-ux/AI-Game-Studio/blob/codex/roblox-research-playbook/docs/roblox/PLAYBOOK.md).

## Spielidee und Modus

Laufe auf drei Spuren vor der Lava davon. Wechsle die Spur, überspringe eine Hürde oder rutsche unter einer Schranke durch. Folge den Münzen bis zum Ziel. Ein Lauf ist etwa 560 Studs lang und auf rund 20 bis 30 Sekunden ausgelegt. Auf demselben Server läuft die Gruppe gleichzeitig auf derselben Strecke. Jeder kann gewinnen, seine eigenen Münzen sammeln und seinen Rekord verbessern.

| Abschnitt | Was die Spieler erleben | Wie es funktioniert |
| --- | --- | --- |
| Lobby | Kurzer Countdown. Das Ziel ist sichtbar beschrieben. | Alle spielfertigen Spieler starten zusammen. Wer später beitritt, steigt beim nächsten Start ein. |
| Spuren lernen | Eine Münzspur zieht von der Mitte nach links. | Das erste Übungshindernis zeigt, warum sich ein Wechsel lohnt. |
| Springen und rutschen | Erst die Hürde, danach die deutlich anders aussehende Schranke. Jeweils erscheint die passende Tastatur- oder Wischanweisung. | Berührungen in der Übung geben Rückmeldung. In der Mitte liegen Übungsmünzen, außen bleibt Platz zum Ausweichen. |
| Hauptstrecke | Die Lava rückt näher. Wechselnde Hindernisse, Erholungsstellen und Münzwege lassen mehrere sinnvolle Ansätze zu. | Der Server wählt die Wellen für den ganzen Server. Mindestens eine Spur bleibt frei. |
| Eissprint | Der vorhandene Eisabschnitt führt mit sichtbarem Fortschritt und der Lava im Rücken zum Ziel. | Distanz und verbleibende Zeit stehen im HUD. Treffer und Sieg werden pro Spieler gewertet. |
| Ergebnis und nächster Lauf | Ergebnis mit Grund, Distanz, Münzen und Bestleistung. Danach läuft der Countdown im Ergebnis weiter. | Sind alle fertig, startet der Countdown. Ein frühes Ausscheiden unterbricht die Runde der anderen Spieler nicht. |

## Steuerung, Welt und Fortschritt

- **Tastatur:** A/D oder Pfeile für die Spur, Leertaste für Sprung und S oder Pfeil runter zum Rutschen. **Handy:** seitlich, nach oben oder nach unten wischen. Die Anzeige richtet sich nach der gerade bevorzugten Eingabe.
- Hürde und Schranke bekommen klar unterscheidbare Farben und Formen. Streckenmitte, Figuren und Hindernisse bleiben lesbar. Münzen zeigen eine mögliche Route. Ton ergänzt die sichtbare Rückmeldung.
- Die Spielfigur kommt beim Lauf automatisch voran. Die Lava hat ein sichtbares Zeitlimit. Spätere Änderungen an Tempo oder Trefferflächen werden gegen die Reaktionszeit auf der Strecke geprüft.
- Der persönliche Distanzrekord ist das erste Ziel über mehrere Runden. Siege und Münzen nutzen die vorhandene Progression. Langzeitmotivationen wie kosmetische Laufspuren, neue Streckenabschnitte oder weitere Modi sind mögliche nächste Versionen. Eine kosmetische Spur ist auch die erste Option für ein späteres faires Kaufangebot.

## Ausbau nach dem ersten Spieltest

| Priorität | Idee | Wann sie sinnvoll wird |
| --- | --- | --- |
| 1 | V5 bietet zwei optionale Bonusspuren mit je drei lila Münzen. Ein sauberer Sprung und ein sauberes Rutschen machen die jeweilige Münzkette sammelbar. | Im Spieltest beobachten, ob erfahrene Spieler die Bonusspuren von sich aus ausprobieren. |
| 2 | Tagesstrecke mit festem Kurs für alle, persönlicher Zeit und identischer Startausrüstung. | Gemeinsames Vergleichen ist gefragt und Zeitmessung sowie Speicherung funktionieren zuverlässig. |
| 3 | Endloslauf mit längeren Erholungsstellen und stetig steigendem Tempo. | Spieler erreichen das bisherige Ziel regelmäßig und wollen längere Läufe. |
| 4 | Verdienbare Farben für die Laufspur, später optional ein klar bepreistes kosmetisches Angebot. | Spieler kehren für die Strecke zurück. Die Gestaltung hat keinen Einfluss auf Trefferfläche, Tempo oder Wertung. |

Beim ersten Spieltest interessiert vor allem, wo Spieler hängen bleiben. Start, gesehene Übungsabschnitte, erstes Ergebnis und erneuter Start reichen als erste Beobachtungen. Ein unbekanntes Hindernis kündigt sich früh durch seine Form an. Ein Treffer soll sich anders anfühlen als ein Münzfund. Das Finish schließt den Lauf sichtbar ab.

## Umsetzung und Abnahme

| Stufe | Arbeit und messbares Ergebnis |
| --- | --- |
| 1. Spielkern | Onboarding, Torhöhe, Trefferfeedback und Wiederholung in die vorhandene Welt integrieren. Ein vollständiger Lauf prüft Spurwechsel, Sprung, Rutschen, Münzen, Sieg und nächste Runde. |
| 2. Sonderfälle | Sichere Strecke über mehrere Seeds prüfen. Verlust und Respawn prüfen. Zwei Studio-Spieler können dieselbe Münze separat erhalten und unabhängig ihr Ergebnis erreichen. |
| 3. Verständlichkeit | Fünf neue Spieler als erstes Testziel. Mindestens ein echtes Handy. Beobachten, ob sie beim ersten Lauf selbständig die Spur wechseln, springen, rutschen und einen zweiten Lauf starten wollen. |
| 4. Private Abnahme | Speichern und Laden mit erneutem Beitritt in einer privaten Roblox-Version prüfen. Gerätebedienung, Performance, Sounds und Asset-Rechte testen. Erst dann Titel, Icon, Beschreibung und Altersfreigabe fertigstellen. |
| 5. Nach Freigabe | Veröffentlichung durch den Eigentümer freigeben lassen. Starts, erreichte erste Herausforderung, beendete Runden und zweite Läufe beobachten. Daraufhin die größte Hürde im Spiel verbessern. |

## Erste Tests, die ein Build bestehen soll

- Die Übung lässt sich mit Spurwechsel, Sprung und Rutschen absolvieren. Ein verfehltes Übungshindernis beendet den Lauf nicht. Im Hauptteil löst dieselbe Berührung einen Treffer aus.
- Die Schranke lässt den getesteten Avatar beim Rutschen kontaktfrei durch. Aufrecht entsteht weiterhin ein Treffer. Unterschiedliche Avatargrößen gehören in die private Abnahme.
- Beim Sieg werden Ergebnis, Münzen und Rekord korrekt angezeigt. Beim Verlust erscheinen Grund und Distanz. Der nächste Start löscht das Ergebnis und setzt Steuerung und Anzeige zurück.
- In einem Zweispielertest beendet der erste Sieg den Lauf des zweiten nicht. Eine gemeinsame Runde mit zwei Menschen und ein Wiederbeitritt mit gespeicherten Werten gehören zur privaten Abnahme.
