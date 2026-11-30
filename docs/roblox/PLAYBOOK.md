# Roblox-Handbuch für AI Game Studio

Für eigene Roblox-Spiele vom ersten Entwurf bis zum Release. Die Vorschläge für Lava Runner sind Experimente. Die [Videothek](VIDEO_LIBRARY.md) enthält 37 Videos mit Zeitmarken und Anwendungen. Recherche- und Regelstand 30. November 2026.

## 1. Spielidee klein genug machen

- Schreibe einen Satz mit Tätigkeit, Hindernis und Ziel. Für Lava Runner passt „Wechsle zwischen drei Spuren und erreiche das Ziel vor der Lava.“ Wenn ein Neuling den Satz nach einer Runde anders beschreibt, schau dir an, was das Spiel tatsächlich vermittelt.
- Entwirf drei Ebenen. **Sekunden** für Bewegung und Rückmeldung, **eine Runde** für das Ziel, **mehrere Runden** für eine Bestleistung oder einen freigespielten Gegenstand. Gib jede Belohnung für eine beobachtbare Handlung aus.
- Baue zuerst einen Abschnitt mit Start, Hindernis, Ziel und Wiederholung. Ändere im ersten Test nur eine Sache, etwa den Abstand zur ersten Schranke. Lade eine zweite Person ein und beobachte den Ablauf, bevor du Regeln erklärst.
- Verwende fremde Spiele als Quelle für Muster wie kurze Runden oder klare Orientierung. Entwirf dafür eigene Strecken, Namen, Figuren, Grafiken und Sounds.

[Roblox über Spielschleifen](https://create.roblox.com/docs/production/game-design/core-loops) · [Prototypen und Playtests](https://create.roblox.com/docs/production/game-design/prototyping) · [Videos zu Spielidee und Einstieg](VIDEO_LIBRARY.md#spielidee-und-einstieg)

## 2. Einstieg in der Bewegung erklären

Führe jede Aktion an einer Stelle ein, an der man sie ohne großen Rückschlag ausprobieren kann. Eine Münzspur demonstriert den Spurwechsel. Eine niedrige Hürde macht Springen verständlich. Eine eindeutig erkennbare Schranke folgt erst danach. Kurze Hinweise erscheinen nahe der Aktion und können nach einem Fehlversuch erneut erscheinen. Ein Tester soll bereits beim ersten Erfolg erkennen, dass seine Eingabe gewirkt hat.

**Experiment für Lava Runner V4**

| Abschnitt | Gestaltung | Beobachtung |
| --- | --- | --- |
| Start | Die Lava ist sichtbar. Die erste Münzspur hat einen klaren Spurwechsel. | Bewegt sich der Spieler rechtzeitig in die richtige Spur? |
| Erstes Hindernis | Zeige eine gut erkennbare Hürde mit kurzer, geräteabhängiger Eingabehilfe. Eine freie Spur bleibt möglich. | Versteht der Spieler, dass er springen oder ausweichen kann? |
| Zweites Hindernis | Die Schranke hat eine andere Form und lässt Raum zum Rutschen. | Erkennt der Spieler, dass dieselbe Taste wie bei der Hürde hier nicht hilft? |
| Ergebnis | Zeige Distanz, Münzen, persönlichen Rekord und wann der nächste Lauf beginnt. | Beginnt der Spieler freiwillig einen weiteren Lauf? |

Für einen ersten qualitativen Test reichen fünf neue Spieler als Arbeitsziel. Halte pro Person den ersten Stolperpunkt und die Reaktion fest. Diese kleine Gruppe eignet sich zum Finden von Problemen. Kennzahlen wie Tag-1-Rückkehr brauchen deutlich mehr Beobachtungen und eine klar definierte Kohorte.

[Roblox zu visuellen, zeitgesteuerten und kontextabhängigen Hinweisen](https://create.roblox.com/docs/production/game-design/onboarding-techniques) · [Onboarding und Rückkehr](https://create.roblox.com/docs/production/game-design/onboarding) · [Onboarding-Funnel](https://create.roblox.com/docs/production/analytics/funnel-events)

## 3. Strecke, Schwierigkeit und Spielgefühl

- **Sichtlinie messen.** Stoppe im Playtest an der Stelle, an der ein Hindernis erstmals erkennbar ist. Die grobe Zeit bis zum Kontakt ergibt sich aus sichtbarer Distanz geteilt durch Tempo. Miss anschließend, wie lang Eingabe, Spurwechsel oder Landung im Spiel tatsächlich dauern. Prüfe den schnellsten Zustand und enge Displays mit.
- **Wellen im Zusammenhang prüfen.** Eine freie Spur pro Welle reicht als Regel nicht aus. Prüfe den erreichbaren Übergang zur nächsten freien Spur, vor allem nach Sprüngen, Engstellen und Tempo-Boosts. Halte Seeds und wichtige Positionen fest, damit ein Fehler wiederholbar ist.
- **Abwechslung mit Entscheidungen schaffen.** Wechsle gut lesbare Wellen mit kurzen Erholungspassagen. Ein möglicher nächster Prototyp bietet eine zweite, anspruchsvollere Linie mit Bonusmünzen. Der sichtbare freie Korridor bleibt durchgängig.
- **Kamera auf die Strecke abstimmen.** Prüfe, ob der Blick Vorlauf für die nächste Entscheidung lässt. Vermeide Deko oder Kamerawackeln, die die erste Silhouette einer Hürde verdecken. Teste jede Kameraänderung auch bei Respawn und Rundenende.
- **Form und Ton nutzen.** Lass Hürden, Schranken und blockierte Spuren an ihrer Silhouette erkennbar sein. Gib Münzen, Treffer und Ziele unterscheidbare kurze Sounds. Die gleiche Information muss auch bei stummem Ton verständlich sein.
- **Details nach dem Streckentest hinzufügen.** Wiederverwendbare Abschnitte, dezente Partikel und gezielte Beleuchtung lassen sich leichter abstimmen, wenn Trefferflächen und Abstände bereits funktionieren.

[Videos zu Strecke, Kamera und Welt](VIDEO_LIBRARY.md#strecke-kamera-und-welt) · [Roblox-Fallstudie zu Sounddesign](https://create.roblox.com/docs/resources/beyond-the-dark/sound-design)

## 4. Eingaben und UI auf echten Geräten prüfen

- Definiere Spielaktionen wie „nach links“, „nach rechts“, „springen“ und „rutschen“. Binde pro Eingabegerät die passende Taste, Geste oder Schaltfläche an dieselbe Aktion. Wechsle Anweisungen mit dem tatsächlich verwendeten Eingabegerät.
- Prüfe im Spiel, ob ein Touch auf dem HUD als Wischgeste durchrutscht. Halte Streckenmitte und Sicht auf die nächste Welle frei. Teste, ob Bildschirmränder, Roblox-Oberfläche oder Geräte-Aussparungen eine Steuerung überdecken.
- Nutze Größenbegrenzungen und flexible Abstände. Prüfe kurze deutsche und längere übersetzte Labels. Kombiniere Farbe mit Symbol, Form oder Text. Blitze, starkes Wackeln und Hinweise per Ton brauchen eine gut erkennbare Alternative.
- Teste Studio für schnelle Wiederholungen und mindestens ein schwächeres echtes Handy für Leistung und Daumenreichweite. Vergleiche Bildzeit, Speicher und Eingabegefühl unter gleichen Grafikeinstellungen. Mache einen zweiten Durchlauf nach einigen Minuten auf demselben Gerät.

[Videos zu Oberfläche, Eingaben und Geräten](VIDEO_LIBRARY.md#oberfläche-eingaben-und-geräte) · [Adaptive Gestaltung](https://create.roblox.com/docs/production/publishing/adaptive-design) · [Barrierefreiheit](https://create.roblox.com/docs/production/publishing/accessibility) · [Performance](https://create.roblox.com/docs/performance-optimization)

## 5. Luau, Mehrspieler und Agenten sinnvoll einsetzen

- Der Server verwaltet Rundenzustand, Münzen, Fortschritt und Sieg. Der Client zeigt Kamera, HUD und unmittelbares Feedback. Prüfe Belohnungen pro Spieler und Runde. Bei zweimaligem Kontakt mit derselben Münze erhält derselbe Spieler sie einmal.
- Modellier `Lobby → Lauf → Ergebnis → Lobby` als klare Zustände. Setze Figur, Kamera, Eingaben und temporäre Werte bei Neustart oder Tod zurück. Teste explizit, dass das Ergebnis eines Spielers die Runde seiner Freunde nicht beendet.
- Teste Start, Spurwechsel, Sprung, Rutschen, Münze, Tod, Ziel und erneuten Start im richtigen Studio-Modus. Starte einen zweiten Client. Prüfe spätes Beitreten, Verlassen, Respawn und Verhalten bei Netzverzögerung. Simulierte Eingabe prüft den Ablauf. Ein menschlicher Test prüft Verständlichkeit und Spielgefühl.
- Wenn du neue Server-Authority-Funktionen ausprobieren möchtest, beginne in einer kleinen Kopie. Überprüfe verfügbare Engine-Einstellungen, Prediction, Rollback, Bewegungsgefühl und Belastung unter Verzögerung, bevor du die Bewegung im Hauptspiel migrierst.
- Gib einem Agenten eine kleine überprüfbare Aufgabe. Beispiel: „Erzeuge eine Hinderniswelle mit zwei alternativen Linien. Miss die Zeit vom ersten Sichtkontakt bis zur Hürde. Zeige den Seed und den Studio-Test.“ Entscheide vor Skriptsync, welche Kopie den aktuellen Stand hält.
- Nutze Studio-MCP für Scene Tree, Skripte, Play, Eingaben und Konsole. Automatisiere wiederkehrende Spielflüsse. Ein Compilerlauf belegt die Syntax. Ein Studio-Lauf belegt den beobachteten Spielablauf. Schreibe in den Testbericht, welcher Fall tatsächlich durchgelaufen ist.
- Prüfe bei fremden Assets Herkunft, Rechte, enthaltene Skripte und ob das Ziel-Experience Sounds verwenden darf. Erfasse freigegebene Quellen im [Asset-Register](../ASSET_REGISTER.md).

[Videos zu Luau, Mehrspieler und Performance](VIDEO_LIBRARY.md#luau-mehrspieler-und-performance) · [Videos zu KI und Werkzeugen](VIDEO_LIBRARY.md#ki-werkzeuge-und-arbeit-im-repo) · [Studio-Testmodi](https://create.roblox.com/docs/studio/testing-modes) · [Studio-MCP](https://create.roblox.com/docs/studio/mcp) · [Server Authority](https://create.roblox.com/docs/projects/server-authority)

## 6. Veröffentlichung, Wachstum und Einnahmen

1. **Eine private Testversion vorbereiten.** Lege den zu prüfenden Build und die Zielgruppe fest. Prüfe das Gerät, eine vollständige Runde, Wiederholung, zwei gleichzeitig spielende Personen sowie Speichern und Laden in der privaten Umgebung. Prüfe Asset-Rechte und den Inhaltsfragebogen für das gewählte Publikum.
2. **Die Spielseite erklärt eine echte Handlung.** Ein Thumbnail zeigt Avatar, sichtbare Lava und ein Hindernis. In einer Gameplay-Vorschau sieht man einen typischen Spurwechsel und den Anlass dafür. Verwende das Spielerlebnis, das in der Version wirklich verfügbar ist.
3. **Vier Stufen beobachten.** Neue Spieler starten einen Lauf, schaffen die erste Herausforderung, erreichen ein Ergebnis und beginnen erneut. Werte Abbrüche pro Schritt aus. Wenn du etwas änderst, halte Version und Zeitraum fest. Bei genug Nutzern lässt sich eine einzelne Hypothese per Experiment vergleichen.
4. **Reichweite später ausbauen.** Trenne Besuche von Spielern, die tatsächlich laufen, wiederkommen oder mit Freunden spielen. Vor einer bezahlten Kampagne Ziel, Kostenrahmen und Messung festlegen. Bei wenigen Teilnehmern liefert beobachtetes Spiel mehr Aufschluss als ein kleines A/B-Experiment.
5. **Ein verständliches Angebot testen.** Für Lava Runner bietet sich eine kosmetische Laufspur mit fixer Leistung an. Sie soll Geschwindigkeit, Trefferfläche und die Chancen auf einen Sieg unabhängig vom Kauf lassen. Prüfe Produktbeschreibung, Preis im Creator Hub und den Kauf-Flow in einer freigegebenen Testumgebung.

Der Creator Hub unterscheidet beim öffentlichen Zugang zwischen 16+ und Roblox Kids/Select. Für jüngere Zielgruppen gelten zusätzliche Anforderungen an den Creator-Account und eine Prüfung des Spiels. Prüfe die Tabelle für das geplante Publikum vor jedem Veröffentlichungsschritt, da sich die Regeln ändern können.

[Videos zu Release, Reichweite und Einnahmen](VIDEO_LIBRARY.md#release-reichweite-und-einnahmen) · [Spiele veröffentlichen](https://create.roblox.com/docs/production/publishing/publish-games-and-places) · [Publikumsregeln](https://create.roblox.com/docs/production/publishing/kids-and-select) · [Discovery](https://create.roblox.com/docs/discovery) · [Monetarisierung](https://create.roblox.com/docs/production/game-design/monetization-foundations)

## Vorlage für den nächsten Playtest

| Festhalten | Eintrag |
| --- | --- |
| Build und Strecke | Commit oder Dateiversion, Seed, Gerät und Eingabe |
| Hypothese | Welche konkrete Änderung hilft wem und bei welcher Aktion? |
| Beobachtung | Erste gelungene Aktion, erstes Hindernis, Ursache eines Abbruchs oder Todes |
| Ende | Ziel erreicht, freiwilliger Wiederholungsversuch, beobachteter UI- oder Eingabefehler |
| Entscheidung | Was wird im nächsten Durchlauf gezielt geändert oder weiter geprüft? |
