# Ausführbare Aufträge

## PHY-3D-001 · Isolierte 3D-Testbahn

Priorität nach Foundation Build 51. Zielmodus, High Reasoning; der folgende Auftrag hat 3578 Zeichen (ohne Codeblock). Persönliche Abnahme vor produktiver Integration.

```text
Ziel: Isolierte, spielbare echte 3D-Testbahn für Hafengrün auf Basis des aktuellen Foundation-Branches (Build 51). Lies AGENTS.md und die neue Roadmap, docs/DESIGN_DIRECTION.md sowie den Abschnitt 3D in docs/ARCHITECTURE.md. Arbeite in experiment/3d-golf (eigener Branch von der dokumentierten Foundation-Basis). Prüfe zuerst HEAD und Release-Tag; keine alten Branches als Basis. Kein Umstieg ohne persönliche Freigabe.

Scope:
- Eigener Testmenü-Eintrag, getrennte Szene und Testzustand; bestehende 2D-Runs, Regeln 5/6/7, Saves, Profil, Inhalte und Steuerung unverändert erhalten.
- Eine kompakte, graue/stilisierte 3D-Testbahn: ebene Referenzstrecke, Banden, geneigte Fläche, Rampe mit Flug/Landung, Brücke mit Weg darunter, Abgrund/Wasser mit Rücksetzung, echtes Loch. Direkte und vertikale Route. Höhe muss physisch wirken; keine rein optische Projektion.
- Erhöhte schräge Übersicht als Standard, alternative Draufsicht zum Vergleich. Am Ball zurückziehen, stufenlos Richtung/Kraft, separat abschlagen, Touch/Maus. Bildschirmzug korrekt in Weltkoordinaten auf Schlag-Ebene abbilden, keine versehentlichen Schläge oder Kamerasprünge. Ball/Landung auch hinter Höhe lesbar, kurze ehrliche Zielhilfe aus derselben Physik, keine Dauervorschau.
- Energie wie Build 51: 2/6 Basis, Kugeln +1 einmal pro Bahn, Münzen getrennt, Reset je Schlag. Durchgehende türkise Leiste mit Zahl, drei Slots und Kosten, dunkeltürkise/cremefarbene UI, korallroter Abschlag. Mindestens Bremse, Schub und Sprung als unabhängige Fähigkeiten, Abprallball vergleichbar; klare Kosten und Verhalten in Luft/Boden. Kein Energie-/Item-Rework.
- Prüfe 3D-Simulationsansatz (fester Tick, native vs. kontrollierte Bewegung) anhand reproduzierbarer Referenzschläge, Sweep/Kontakt, Flug, Ruhezustand, Einlochen und Rücksetzen. Bestehende Katalog-/Regellogik soweit sinnvoll wiederverwenden, dimensionsabhängige Zugriffe isolieren, keine globale Vector2->Vector3-Ersetzung. 3D-Format/Regelkennung getrennt, tickgenaue Kommandos und reproduzierbare Checkpoints; klare Toleranzen dokumentieren, keine plattformübergreifende Bitgleichheit versprechen. UI/Kamera beeinflussen Simulation nicht.
- Geräteorientiert einfache Geometrie, begrenzte Effekte, vorhandene Godot-Laufzeit/GL-Compatibility zunächst erhalten. Diagnose für FPS, Framezeit, Physikzeit, Speicher soweit verfügbar und Wiederholbarkeit. Keine finale Art-/Story-/Hub-/Content-Produktion.

Abnahme: Alte Suites/Fixtures unverändert grün. 3D-Tests: flacher Direkt-/Bandenschlag, Hang auf/ab, Rampenflug/Landung, Brücke oben/unten, Wasser/Abgrund, langsames Einlochen und schneller/seitlicher Vorbeilauf, Fähigkeiten/Energie, keine doppelte Buchung. Wiederholung bei 30/60/120 Render-FPS, dokumentierte Endpositionstoleranz und Ereignisse; sichere Touch- und Layouttests (iPhone/iPad). Testzustand darf keine produktiven Saves/Profil verändern. Gerätemessung 60 FPS Ziel, p95 Framezeit am Budget von 16,7 ms ausweisen, tatsächliche iPhone/iPad-Abnahme offen bis zur persönlichen Geräteprüfung.

Deliver: minimaler Diff, README/Changelog/Versionsakte, relevante vollständige Regressionen und Exporte, freie Version/Buildnummer (frühestens 52). Testrelease mit IPA, Windows/Xogot-ZIP, SHA256 über GitHub Releases; Latest und alte Tags erhalten. chain.yml ist branchgebunden: eigenen expliziten Testrelease-Pfad sicher einrichten, keine kostenpflichtigen Runner. Prüfe Download/Hashes und nenne Commit, Links, Messwerte, Grenzen sowie kurze Geräte-Testanleitung. Stoppe vor Integration in Hauptspiel; umsetzungsreife Dokumentation der Entscheidung 3D vs. 2D.
```

## Historische Aufträge

## INF-001 · Native Probe von sauberem Checkout bauen

Ziel: Einen unabhängig vom Entwicklungsrechner abrufbaren Teststand aus derselben Commit-SHA erzeugen. Kontext: Godot 4.7.2, erste Messbahn, kostenloses öffentliches GitHub-Repo. Abhängigkeit: Initialisiertes, im Connector freigegebenes Zielrepo. Ohne Apple-Mitgliedschaft sind ausschließlich kostenlose Tests aktiv.

Änderungsbereich: CI, Exportskript, Paketierung, Changelog und Abnahmeprotokoll. Kein Eingriff ins Design. Kurzlebiger Branch. Python- und Godot-Tests aus docs/TESTING.md, sauberes Xogot-Archiv öffnen, Windows-Exe starten und Startsignal prüfen. Simulator bauen, booten, App installieren, starten und Startbild/Log mit Buildnummer sichern. Laufzeit und Archivgrößen protokollieren. Bei Fehler Protokollzeile und konkrete Korrektur festhalten. Keine Geräte-FPS aus CI ableiten.

Fertig, wenn Commit/Buildnummer eindeutig sind, beide nativen Pfade grün sind und ein reproduzierbares Paket mit Testanweisung vorliegt. Gerätetest und App-Store-Signierung sind getrennte Abnahmen. Feedback: einmal Richtung/Kraft justieren, abschlagen, rollen lassen, bremsen, Marke setzen und erneut öffnen.

## PHY-002 · Schläge gezielt testen

Abhängig von INF-001 und erstem Bedienungsfeedback. Ziel: drei gespeicherte Referenzschläge (direkt, Bande, Bremse) plus definierte Toleranzen bei 30/60/120 Render-FPS. Erlaubt: app/hole.gd, fairway.gd, Tests und Referenzdaten. Der feste Physiktakt bleibt unabhängig vom Rendering. Budget: p95 Physik ≤2 ms in definierter Geräteszene messen. Fertig bei reproduzierbaren Ereignissen, Sichtkontrolle des Ballpfads und dokumentiertem Gerätegefühl.

## CON-003 · Erste Auftragsprämie aus Daten

Abhängig von PHY-002 und bestätigtem Regelvertrag. Eine Stillstandzone und zwei wählbare Verträge mit fest angezeigter Prämie. Runtime darf nur registrierte Operationen laden. Betroffene Pfade sind content/, Autorentests und Run-Auswertung; keine Kameraänderung. Abnahme: Durchrollen zahlt nichts, Stillstand zahlt genau einmal, Reload dupliziert nichts, Budget/Siegpriorität bleibt korrekt, keine neuen Allokationen pro ruhendem Frame.

## Arbeitsweise

Repository-Instruktionen dauerhaft in AGENTS.md. Cloud-Umgebung pro Repo und Issue als reproduzierbarer Übergabepunkt. Nach aktiviertem GitHub-Code-Review kann ein PR-Kommentar @codex review den Review anfordern. Dieser Arbeitsstand wurde in Codex programmiert. Ein separater externer Cloud-Auftrag hat keine bestätigte Job-ID. Ohne diese ID, PR oder Ergebnisse nie eine externe Ausführung behaupten. Technische, Design- und QA-Arbeit können unabhängig stattfinden, solange sie getrennte Pfade besitzen. MCP für spezifische GitHub-/Notion-Vorgänge einsetzen. Einen wiederkehrenden Prozess erst nach zwei gleichen manuellen Prüfungen in einen Skill überführen.

Quellen: https://developers.openai.com/codex/cloud/ und https://developers.openai.com/codex/integrations/github/
