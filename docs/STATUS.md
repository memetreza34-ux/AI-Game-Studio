# Aktueller Projektstatus

## Lava Runner V5 · 30.11.2026

- Die Strecke bietet in jeder Runde eine optionale Sprungspur und eine optionale Rutschspur. Schilder kennzeichnen beide vor dem Hindernis. Pro Spur sind drei lila Münzen zu je zwei Basismünzen verfügbar. Die Zusatzmünzen stehen im persönlichen Ergebnis.
- Der Server prüft den sauberen Durchgang zum jeweiligen Hindernis. Die Auszahlung wird pro Spieler und Münze einmal gezählt. Der Sammelbereich hinter der Hürde reicht in den Landebogen. Die goldene Münzspur bleibt durchgehend frei.
- Zwei automatisierte Studio-Bonusläufe erreichten jeweils das Ziel und sammelten drei lila Münzen je Spur für insgesamt zwölf Zusatzmünzen. Direktes Berühren der Münze hinter der Hürde und ein aufrechter Treffer an der Schranke führten zu keiner Auszahlung. Ein weiterer Lauf nahm die Goldroute bis ins Ziel. Der gezielte Zweispielertest bestätigte persönliche Münzen und unabhängige Siege.
- In 50 generierten Studio-Strecken waren alle 400 goldenen Wellen frei. Bei allen 100 Bonusspuren lag die nächste Goldroute auf derselben oder einer Nachbarspur.
- Der Test wurde mit einem Studio-Avatar und simulierter Tastatur ausgeführt. Ob neue Spieler die Bonusspuren selbst erkennen und auf einem echten Handy sicher erreichen, gehört in den nächsten Spieltest.

## Lava Runner V4 · 30.11.2026

- Der [Spielplan](LAVA_RUNNER_PLAN.md) legt den gemeinsamen Hauptmodus, den Streckenaufbau, die Progression, denkbare weitere Modi und die Abnahme fest.
- V4 beginnt mit Spurwechsel, Sprung und Rutschen in drei festen Übungen. Übungsberührungen geben Hinweise. Danach folgen zufällige Wellen mit einer erreichbaren Münzspur. Die Schranken hängen 2,75 Studs höher. Ergebnis und Countdown bleiben zusammen sichtbar. Nach Ende der gemeinsamen Runde startet der nächste Lauf nach vier Sekunden.
- Im Studio-Solotest der exportierten V4-Datei wurden alle drei Übungen per Tastatur ohne Übungstreffer absolviert. Das Ziel wurde mit 31 Streckenmünzen, 560 Studs und einem Sieg erreicht. Im Ergebnis erschien der Countdown. In der Folgerunde löste ein Übungstreffer den Hinweis aus und ließ die Lebenspunkte unverändert. Ein simulierter Sturz zeigte das persönliche Ergebnis. Der nächste Start nach dem Respawn war bestätigt.
- Im gezielten Studio-Zweispielertest sammelten beide dieselbe Münze jeweils für sich und erreichten unabhängig das Ziel. Der Test positionierte beide Avatare. Ein kompletter gemeinsamer Lauf mit zwei Menschen steht aus.
- Die Studio-Prüfung mit 50 Seeds bestätigte 50 unterschiedliche Layouts und bei allen 400 Wellen eine freie Münzspur, die höchstens eine Spur vom vorigen Münzweg entfernt lag. Im simulierten iPhone-Querformat passten Anzeige und Shop in den sichtbaren Bereich. Die Steuerungshilfe zeigte Wischgesten.
- Vor der öffentlichen Veröffentlichung gehören echte Handy- und Erstspielertests, private Überprüfung der Datenspeicherung sowie die Asset- und Zielgruppenfreigabe zur Abnahme.

## Lava Runner V3 · 30.11.2026

- Die Kopie der vorhandenen Lava-Runner-Map enthält faire Hinderniswellen, Hinweise für den Einstieg, Fortschritt bis zum Ziel, den richtigen Lava-Abstand und persönliche Laufergebnisse. Freunde können die gleichen Münzen jeweils für sich sammeln und unabhängig voneinander ins Ziel kommen.
- Der Luau-Compiler, die Rojo-Zuordnung und die Skill-Dateien wurden geprüft. Der automatisierte Studio-Einzeltest erreichte das Ziel, zeigte das persönliche Ergebnis und beobachtete eine neue Strecke in der Folgerunde. Ergebnis des ersten bestätigten V3-Laufs: 34 Streckenmünzen, 560 Studs, ein Sieg.
- Der gezielte Studio-Test mit zwei Spielern bestätigte dieselbe Münze für beide, zwei getrennte Siege mit je 560 Studs, die beiden HUDs und die Folgerunde. Dafür positionierte das Testskript die Avatare gezielt. Im vorangehenden parallelen Test mit simulierten Tastatureingaben schied ein Avatar vorzeitig aus. Ein vollständiger Lauf von zwei Personen auf eigenen Geräten steht aus.
- Die Build- und Testbefehle stehen im [Roblox-Workflow](ROBLOX_WORKFLOW.md). Die Analyse umfasst [zehn Spiele aus der aktuellen Chart](ROBLOX_BENCHMARK_2026-11-30.md). Die vorhandene lokale Karte wird zum Bauen gebraucht.
- Vor dem öffentlichen Roblox-Start stehen Geräte- und Nutzerfeedback, ein privater Test der Datenspeicherung und der Creator-Dashboard-Fragebogen an.

## Runner-V2-Entwurf · 21.10.2026

**Zuletzt aktualisiert:** 21.10.2026
**Aktueller Fokus:** Bestehendes Roblox-Runner-Spiel im Subway-Surfers-Stil verbessern; kein Redesign als Tower-Spiel.

## Nachgewiesener GitHub-Stand am 21.10.2026

- Auf Feature-Branch `feature/roblox-runner-gameplay-v2` liegt ein erster, modularer Luau-Entwurf mit sicherem Wellen-Generator, Schwierigkeitsstufen, Combo-/Rush-Zustandsautomat, Rojo-Mapping, Studio-Testskript und Integrationsanleitung.
- **Nicht integriert:** Die eigentliche Roblox-`.rbxlx`-Datei und ihre vorhandenen Bewegungs-/Hindernisskripte liegen nur lokal vor und können hier nicht eingesehen werden. Das neue Modulpaket verändert die vorhandene Map nicht.
- **Tests:** GitHub-Dateien geschrieben; keine Tests in Roblox Studio durchgeführt. Keine spielbare neue Version, kein Gameplay-Video, keine Veröffentlichungsfreigabe nachgewiesen.
- **Nächste Aufgabe für Antigravity lokal:** bestehende Place sichern; tatsächliche Skripte/Assets inspizieren und versionieren; Module in separater Kopie integrieren; Studio-Tests und echte Playtests durchführen; Fehler und Ergebnisse dokumentieren.
- **Scope:** Mehr Hindernisvariation und besondere Momente, ohne vorhandene Runner-Bewegung zu ersetzen; nur servergeprüfte Belohnungen und nachweislich erreichbare sichere Wege. Kein zusätzlicher Shop und keine anderen Plattformprojekte.
- Implementierungsdetails: [Runner-V2-README](../games/roblox/lava-tower/runner-v2/README.md).

---

## Archiv – ursprünglicher Projektstand vom 13.10.2026

**Zuletzt aktualisiert:** 13.10.2026
**Phase:** P0 – Dokumentationsgrundlagen abgeschlossen; **P1 (Ideenwahl) und P2 (Editor-Test) offen**
**Projektzustand:** **Noch kein Spiel gebaut, im Editor getestet oder veröffentlicht.**

## Bestätigt und erledigt
- Das öffentliche GitHub-Repository AI-Game-Studio wurde erfolgreich eingerichtet.
- Zentraler Einstieg (README), verbindliche Regeln für KI-Agents (AGENTS.md, CLAUDE.md), Projektauftrag, Roadmap, Entscheidungen und Plattformstrategie sind vorhanden.
- Technische Anleitungen zu Roblox Studio MCP / Fortnite UEFN MCP, Qualitätsgates, Monetarisierung, technische Struktur, Spielvorlage, Asset-Register und Übergabevorlage sind vorhanden.
- GitHub-Issue- und Pull-Request-Vorlagen sind angelegt.
- Sechs nummerierte Arbeitspakete sind als Issues erfasst.
- Roblox ist die **vorläufige** Erstempfehlung; finale Plattform- und Spielentscheidung ist **offen**.

## Operativer Aufgabenplan
| Reihenfolge | Aufgabe | Zustand |
| --- | --- | --- |
| 1 | [#1 Erste Plattform und Spielidee auswählen](https://github.com/memetreza34-ux/AI-Game-Studio/issues/1) | Offen |
| 2 | [#2 Roblox Studio MCP mit Codex/Claude wirklich testen](https://github.com/memetreza34-ux/AI-Game-Studio/issues/2) | Offen |
| 3 | [#3 MVP-Spezifikation und Projektstruktur](https://github.com/memetreza34-ux/AI-Game-Studio/issues/3) | Offen |
| 4 | [#4 Ersten spielbaren Kern-Loop entwickeln](https://github.com/memetreza34-ux/AI-Game-Studio/issues/4) | Offen |
| 5 | [#5 Spieltests und Go/No-Go](https://github.com/memetreza34-ux/AI-Game-Studio/issues/5) | Offen |
| 6 | [#6 Veröffentlichung und Monetarisierung vorbereiten](https://github.com/memetreza34-ux/AI-Game-Studio/issues/6) | Offen; Veröffentlichung nur nach Freigabe |

## Noch nicht bestätigt / nicht vorhanden
- Keine verbindliche Spielidee und kein finaler Game-Loop.
- Kein Nachweis, dass ein KI-Agent in **diesem** Projekt tatsächlich Roblox/UEFN steuert.
- Keine Luau-/Verse-Spielimplementierung, keine lauffähige Szene, keine Playtests.
- Keine Spielerzahlen, Analytics, Einnahmen oder öffentliche Veröffentlichung.
- Keine individuell geprüften Teilnahme- oder Auszahlungsvoraussetzungen.

## Unmittelbar nächster Schritt
**Issue #1**: drei kleine, originelle Spielideen mit docs/IDEA_SELECTION.md bewerten und den Eigentümer die erste Plattform und das MVP verbindlich festlegen lassen. Parallel kann **Issue #2** als isolierter Editor-/MCP-Proof im Testprojekt geprüft werden, sobald der Entwicklungsrechner erreichbar ist.

## Blocker / Risiken
- Auswahl des Produkts braucht eine explizite Entscheidung.
- Echtzeit-Studio-/MCP-Tests benötigen lokalen Editorzugriff.
- Externe Auszahlungen, Konten, Rechtslage und Regeln sind individuell zu prüfen; keine sensiblen Angaben in dieses öffentliche Repo.
- Die Monetarisierung ist noch ungetestet und nicht garantiert.

## Regel für kommende Agents
Nach jeder substanziellen Arbeit **Datum, realen Implementierungsstand, getestete Schritte, offene Risiken, Commits/PRs und nächsten Task** hier aktualisieren. Nicht ausgeführte Tests nie als bestanden kennzeichnen.
