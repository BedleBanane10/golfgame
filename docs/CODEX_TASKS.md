# Ausführbare Aufträge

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
