# Entwicklungsregeln

Lies README, den aktuellen Meilenstein in docs/ROADMAP.md, den zugehörigen Entwicklungsauftrag und die betroffenen Module. Implementierter Stand steht im Changelog. Der GDD beschreibt das Ziel. Entscheidend für die Freigabe sind reproduzierbare Belege.

* Halte eine gemeinsame native Codebasis für iPhone, iPad und Windows. An der Simulation ändern ausschließlich Spielkommandos den Zustand. Eingabesystem, Darstellung und HUD lesen ihre Ergebnisse.
* Arbeite pro Auftrag in einem eigenen Branch. Weise überlappende Pfade einer Person oder einem Agenten zu. Neue Inhaltsdefinitionen dürfen ausschließlich registrierte deklarative Bausteine nutzen. Überarbeite Speicherdaten mit Migration und einer alten Beispieldatei.
* Zu jedem PR gehören Ziel, Testbefehl, tatsächliches Ergebnis, bekannte Einschränkungen sowie Auswirkungen auf Frametimes und gespeicherte Daten. IDs, bestehende Regeln und Inhalte brauchen beim Umbau explizite Regressionstests.
* Keine privaten Projektlinks, Chatprotokolle, Gerätekennungen, Schlüssel oder Profile im öffentlichen Repository. Kein Store-Upload oder kostenpflichtiger Lauf ohne explizite Freigabe. Die Apple-Mitgliedschaft ist bis zur inhaltlichen Fertigstellung zurückgestellt.
* Prüfe Engine-Version, Headless-Import, Start, Szenentest, Python-Tests und betroffene Exporte. Für reine Dokuänderungen genügt Link-/Inhaltsprüfung. Free-Tier-Tests und die spätere signierte Distribution getrennt ausweisen.
* Zentrale kreative Änderungen mit Hypothese, Vergleich und Abnahmekriterium vorlegen. Debug-Menüs und interne Testdaten nur in gekennzeichneten Testvarianten. Bei anhaltend unklarem Spielgefühl persönliches Feedback vor Content-Produktion auswerten.

## Code Review Rules

Prüfe doppelte Prämien, unzulässiges Wiederaufladen der Bremse, negative Schlagbudgets, Inhaltsverweise, plattformabhängige Eingaben, unbeabsichtigten Export privater Dateien, Abweichung zwischen Buildnummer im HUD und Artefakt sowie unerwartete CI-Kosten.
