# Content hinzufügen

Der lauffähige Autoren-Prototyp liegt in tools/fixtures/catalog. Er wird separat vom Spiel ausgeliefert. Eine Definition pro Datei unter defs/, deutsche und englische Texte unter locale/. Das Schema 1 besitzt id, name, tags, rarity, requires und rules. IDs wie ability.brake bleiben nach Veröffentlichung stabil. Für Schemawechsel eine Migration und einen alten Testkatalog behalten.

Jede Regel enthält on, all, none, limit_per_hole und effects in Ausführungsreihenfolge. Erlaubte Ereignisse, Prädikate, Wertebereiche und Bausteine sind in tools/validate_content.py registriert. Beispiel: challenge.zone_stop hört auf ball_stopped, fordert in_target_zone, zahlt höchstens einmal zwei Münzen. ability.brake fordert rolling und skaliert die Geschwindigkeit einmal auf 28 %. Das sind Autorentestwerte. Abweichende Tuningwerte der Messbahn sind kein freigegebenes Balancing.

1. Vorhandene Definition mit passendem Verhalten kopieren, eindeutige ID setzen, Texte in beiden Sprachen ergänzen.
2. Bestehende Tags, Trigger und Effekte kombinieren. Abhängigkeiten explizit deklarieren. Keine beliebig ausführbaren Ausdrücke in JSON.
3. Mit python3 tools/validate_content.py <katalogpfad> prüfen. Der Validator weist u. a. fehlende Verweise, Zyklen, ungültige Trigger/Werte, widersprüchliche Bedingungen und pro Tick ausgezahlte Belohnungen zurück.
4. Neue Operationen brauchen eine reale Spielsituation, Autorentest, Laufzeittest und dokumentierte Reihenfolge. Zunächst Aktivierung → Bedingungen → Ladung prüfen → Effekte in Reihenfolge → Ladung verbuchen, als ein Vorgang. Keine Rekursion innerhalb eines Ereignisses.
5. Vor dem Einsatz als echter Content werden Interpreter und Katalog im Godot-Run verbunden und mit identischen Fixtures geprüft. Gegnerbewegung, Geometrie und Bossverhalten brauchen gegebenenfalls neuen Code. Simulatoren dürfen dieselben Laufzeitregeln per Headless-Szene nutzen.
