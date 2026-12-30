# Entwicklungsregeln

Lies vor Arbeitsbeginn den [gemeinsamen Projektstand](docs/PROJEKTSTATUS.md).

## Verbindlich vor Abschluss jedes Auftrags

* Persönlich abgenommen sind Builds 60 bis 69 (v0.29.0-build.69). Build 70 bleibt Test. Pro Build eine eindeutige fortlaufende Nummer aus project.godot. Hafengrün · Build N · Test/Freigegeben · Kurzthema, vVERSION-build.N, Hafengruen-BN.ipa. Standard nur unsignierte ARM64-LiveContainer-IPA und SHA256SUMS.txt. Weitere Exporte nur auf ausdrückliche Anforderung. README-Downloads nach Veröffentlichung prüfen. Historische Releases, Namen, Tags und Dateien erhalten. Nur nach persönlicher Abnahme auf Freigegeben und Latest setzen.
* Ein sichtbarer Testmodus mit 3–5 Testpunkten, getrennten Profilen und Spielständen. Alte Regeln fortsetzbar halten. Keine Testdaten automatisch übernehmen. Nach Abnahme gemeinsame Basis aktualisieren, Testpunkte ersetzen und alte Testzugänge entfernen.
* Bei jeder Änderung README.md im selben Branch aktualisieren und den Diff prüfen. Spielbare Builds über GitHub Releases bereitstellen, verifizierte Downloadlinks und Release-Link im Abschlussbericht nennen.
* Zu jedem spielbaren Hafengrün-Build eine unsignierte ARM64-Geräte-IPA für LiveContainer erstellen, prüfen und als Download bereitstellen. Lokaler Ablauf siehe README. Öffentliche GitHub-Testreleases von Hafengrün sind dauerhaft auch vor der Geräteabnahme freigegeben. Als Vorabversion mit unverändertem Latest veröffentlichen. Die stabile Freigabe erfolgt separat nach Abnahme. GitHub zuerst verwenden und geprüfte HTTPS-Links direkt zu den Release-Dateien liefern. Spezifische Freigabevorgaben für einzelne Versionen beachten. Falls eine weitere Freigabe erforderlich ist, konkret nachfragen. Keine internen Arbeitsbereichslinks als Downloads anbieten.

## Arbeitsweise

Lies zuerst den konkreten Auftrag. Suche betroffene Symbole und lies nur relevante Dateibereiche. Nutze README, ROADMAP, GDD, Changelog oder andere Projektdokumente nur für die jeweils nötige Frage (Routing: docs/TOKEN_EFFICIENCY.md). Entscheidend für die Freigabe sind reproduzierbare Belege.

* Halte eine gemeinsame native Codebasis für iPhone, iPad und Windows. An der Simulation ändern ausschließlich Spielkommandos den Zustand. Eingabesystem, Darstellung und HUD lesen ihre Ergebnisse.
* Arbeite pro Auftrag in einem eigenen Branch. Weise überlappende Pfade einer Person oder einem Agenten zu. Neue Inhaltsdefinitionen dürfen ausschließlich registrierte deklarative Bausteine nutzen. Überarbeite Speicherdaten mit Migration und einer alten Beispieldatei.
* Zu jedem PR gehören Ziel, Testbefehl, tatsächliches Ergebnis, bekannte Einschränkungen sowie Auswirkungen auf Frametimes und gespeicherte Daten. IDs, bestehende Regeln und Inhalte brauchen beim Umbau explizite Regressionstests.
* Keine privaten Projektlinks, Chatprotokolle, Gerätekennungen, Schlüssel oder Profile im öffentlichen Repository. Kein Store-Upload oder kostenpflichtiger Lauf ohne explizite Freigabe. Die Apple-Mitgliedschaft ist bis zur inhaltlichen Fertigstellung zurückgestellt.
* Prüfe Engine-Version, Headless-Import, Start, Szenentest, Python-Tests und betroffene Exporte. Für reine Dokuänderungen genügt Link-/Inhaltsprüfung. Free-Tier-Tests und die spätere signierte Distribution getrennt ausweisen.
* Zentrale kreative Änderungen mit Hypothese, Vergleich und Abnahmekriterium vorlegen. Debug-Menüs und interne Testdaten nur in gekennzeichneten Testvarianten. Bei anhaltend unklarem Spielgefühl persönliches Feedback vor Content-Produktion auswerten.

## Token-Effizienz

* Kleine, klar abgegrenzte Aufträge; minimale Diffs, keine sachfremden Refactorings. Wiederholte oder unveränderte Informationen nicht ausgeben.
* Terminal: gezielte Suche, begrenzte Ausgabe, keine kompletten erfolgreichen Build-Logs. Nutze `python3 tools/agent_log.py -- <Befehl>` für lange nichtinteraktive Prüfungen; Fehlerstatus und vollständige Logs bleiben erhalten. RTK nur falls bereits vertrauenswürdig installiert; bei Bedarf Rohdaten prüfen.
* Während der Entwicklung gezielte Tests, zur Freigabe weiterhin alle vorgeschriebenen Regressionen und Exporte. Keine Tests oder Diagnosen zugunsten von Tokens auslassen.
* Low/Medium für einfache Aufgaben; High für komplexe Physik, Architektur und Fehleranalyse. Bei Unsicherheit eskalieren. Neue unabhängige Aufgabe in neuer Sitzung; bei langer Sitzung kompakten Übergabestand sichern.
* Kurze Fortschrittsmeldungen; Abschluss: Änderungen, Tests (tatsächlich ausgeführt), Build/IPA, Risiken/Blocker. Token-Metriken nur falls verfügbar, sonst „nicht verfügbar“. Details und Aufgabenformat: docs/TOKEN_EFFICIENCY.md.

## Code Review Rules

Prüfe doppelte Prämien, unzulässiges Wiederaufladen der Bremse, negative Schlagbudgets, Inhaltsverweise, plattformabhängige Eingaben, unbeabsichtigten Export privater Dateien, Abweichung zwischen Buildnummer im HUD und Artefakt sowie unerwartete CI-Kosten.
