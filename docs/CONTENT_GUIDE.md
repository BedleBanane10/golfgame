# Content hinzufügen

## Vorgaben für SIM-003 und SIM-005

Der [Gameplay-Auftrag](GAMEPLAY_REWORK.md) ersetzt widersprüchliche ältere Item- und Bahnregeln für Chain Reaction. Pro alter ID Entscheidung und Umgang mit gespeicherten Referenzen festhalten. Jedes Statistik-, Aktiv- oder Spezial-Item in einem Satz erklären und einzeln testen. Nur registrierte Effekte verwenden. Stufen verbessern dieselbe Eigenschaft. Beispiele im Auftrag sind keine Mindeststückzahlen.

Für jede Bahn eine direkte Linie ohne Pflichtausrüstung und einen lohnenden Umweg belegen. Freie und freigesetzte Kugeln brauchen bahnweit eindeutige IDs. Ressourcen und Freisetzungen auf doppelte Belohnungen prüfen.

## Spielprobe 0.12.0

content/trial.json ergänzt den klassischen Pool um sechs zusätzliche passive Teile und vier registrierte Fähigkeiten. Die Werte und Angebote der Vergleichsrunde sind für reproduzierbare Versuche festgelegt. Bei Regeländerungen müssen Katalogversion, Validator und Referenzfälle zusammen geprüft werden.

## Produktiver Katalog ab 0.11.0

content/builds.json (Schema 2) verknüpft die vorhandenen IDs in content/economy.json mit Regeln. Name, Beschreibung, Preis und Zahlenwert stehen weiterhin im deutschen Shopdatensatz. Das englische Namensfeld dient der Content-Pflege. Die Reihenfolge der passiven Definitionen beeinflusst die Angebote je Seed. Die vier Seltenheiten sind Metadaten und ändern die Gewichte der kurzen Runde noch nicht.

Bei equip sind set_wall, set_brake, add_wall, multiply_drag, multiply_capture und show_bank registriert. Alle numerischen Operationen einer Definition teilen sich den vierten Shopwert. contract_completed und budget_empty erlauben je eine einmalige Schlagbuchung. Für Beispiele zur Kombination siehe tests/build_effects.gd und tools/tests/test_builds.py. Vor dem Export python3 tools/validate_content.py ausführen. Neue sichtbare Angebote benötigen zusätzlich passende Vergleichstexte und eine Prüfung des historischen Pools.

## Separater Autorenprototyp

Der lauffähige Autoren-Prototyp liegt in tools/fixtures/catalog. Er wird separat vom Spiel ausgeliefert. Eine Definition pro Datei unter defs/, deutsche und englische Texte unter locale/. Das Schema 1 besitzt id, name, tags, rarity, requires und rules. IDs wie ability.brake bleiben nach Veröffentlichung stabil. Für Schemawechsel eine Migration und einen alten Testkatalog behalten.

Jede Regel enthält on, all, none, limit_per_hole und effects in Ausführungsreihenfolge. Erlaubte Ereignisse, Prädikate, Wertebereiche und Bausteine sind in tools/validate_content.py registriert. Beispiel: challenge.zone_stop hört auf ball_stopped, fordert in_target_zone, zahlt höchstens einmal zwei Münzen. ability.brake fordert rolling und skaliert die Geschwindigkeit einmal auf 28 %. Das sind Autorentestwerte. Abweichende Tuningwerte der Messbahn sind kein freigegebenes Balancing.

1. Vorhandene Definition mit passendem Verhalten kopieren, eindeutige ID setzen, Texte in beiden Sprachen ergänzen.
2. Bestehende Tags, Trigger und Effekte kombinieren. Abhängigkeiten explizit deklarieren. Keine beliebig ausführbaren Ausdrücke in JSON.
3. Mit python3 tools/validate_content.py <katalogpfad> prüfen. Der Validator weist u. a. fehlende Verweise, Zyklen, ungültige Trigger/Werte, widersprüchliche Bedingungen und pro Tick ausgezahlte Belohnungen zurück.
4. Neue Operationen brauchen eine reale Spielsituation, Autorentest, Laufzeittest und dokumentierte Reihenfolge. Zunächst Aktivierung → Bedingungen → Ladung prüfen → Effekte in Reihenfolge → Ladung verbuchen, als ein Vorgang. Keine Rekursion innerhalb eines Ereignisses.
5. Vor dem Einsatz als echter Content werden Interpreter und Katalog im Godot-Run verbunden und mit identischen Fixtures geprüft. Gegnerbewegung, Geometrie und Bossverhalten brauchen gegebenenfalls neuen Code. Simulatoren dürfen dieselben Laufzeitregeln per Headless-Szene nutzen.
