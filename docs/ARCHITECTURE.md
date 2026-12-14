# Architektur

## Zielarchitektur für [SIM](GAMEPLAY_REWORK.md)

Der Abschnitt „Chain Reaction“ beschreibt Build 49. Dessen ballabhängige Energiepfade sind überholt. In `app/chain.gd` bleiben Start und Verbrauch schlagbezogen. Die Simulation hält eingesammelte Kugel-IDs bis zum Bahnwechsel fest. Darstellung und Vorschau dürfen keine Sammelereignisse auslösen.

Ein gemeinsamer Rechner liefert aus validierten Definitionen und Ausrüstung pro Statistik Grundwert, Beiträge und begrenztes, gerundetes Ergebnis. Simulation, Angebote, Shop und Golfbag lesen dieses Ergebnis. Vorschauen rechnen mit einer Kopie ohne Fortschreiben des Zufallsgenerators. Die Glücksformel mit der Angebotslogik dokumentieren und testen.

Regel 5 rekonstruiert den Run aus Kommandos. Vor der Regeländerung einen alten Speicherstand als Testfall sichern. Die Migration muss eine abweichende Wiedergabe alter Schläge und doppelte Belohnungen verhindern.

## 0.12.0 · Vergleich

Run.start_trial initialisiert Regel 4 im Container 4. FIRST, HALT, MANEUVER und BUOY sind stabile Phasen mit genau einer Auswahl. prepare speichert Bojenentfernung und Ruderseite. Die Rollaktion wird im Schlagprotokoll am Simulationstick festgehalten. Trial gruppiert Zusatzregeln beim Bahnstart, verarbeitet Geschwindigkeitswechsel und liefert eine Vorschau ohne Ressourcenverbrauch. Die Kontaktprüfung folgt der Segmentregel aus Build 44. Das bisherige shot-Format nutzt beim Replay weiterhin die alte Kontaktprüfung.

## Hafenrunde 0.11.0

Regel 3 entnimmt den Angebotspool der Definitionsreihenfolge von content/builds.json. Beim Anlegen der Ausrüstung gruppiert BuildEffects die Operationen nach Ereignis. Aufwertungen kommen vor passiven Teilen, innerhalb jeder Gruppe gelten stabile ID und Regelreihenfolge. Aus dem Inventar rekonstruierbare Effekte werden nicht separat gespeichert. Vergleich und Spiel verwenden dieselbe Auswertung. Die bestehenden Prämien-IDs verhindern doppelte Buchungen.

Der Dateiname harbor.v3 bleibt für die automatische Übernahme bestehen. Container 3 akzeptiert Regeln 1 und 2 samt einzelnem Bremstick. Container 4 akzeptiert Regel 3 mit höchstens 512 Kommandos und 512 KiB. Das vierte Feld eines Schlags ist eine Liste von [Tick, Fähigkeits-ID]. Bislang ist nur eine Aktion ability.brake erlaubt. Der Vergleichszustand enthält die Katalogversion. Vor inkompatiblen Katalogänderungen eine weitere Regelversion und den zugehörigen historischen Katalog sichern.

## Hafenrunde 0.9.0

harbor.gd übersetzt Eingaben in Kommandos. run.gd koordiniert run_state, route_plan, rewards und inventory. Die deterministischen Ströme für Layout, Aufträge, Angebote und Angriff entstehen einmal aus dem Seed. hole_simulation erweitert den alten Kern um die Geometrie aus content/courses.json. fairway liest dieselben Segmente und Ziele. Die 120-Hz-Simulation läuft nur beim Rollen.

sweep.gd berechnet den frühesten Kontakt entlang der relativen Verschiebung mit Kreis oder Kapsel. Bei Gleichstand gilt Rückkehr an die Platte vor Kugelkontakt vor Spielerplatte vor Segment in Datenreihenfolge. Bis zu sechs Kontakte lösen die Restzeit eines Ticks auf. Die Massen sind 1 und 1,4, die Stoßzahl ist 0,92. Der Normalimpuls ist −1,92 mal relative Normalgeschwindigkeit geteilt durch die Summe der inversen Massen. Die Bremse ändert ausschließlich die eigene Geschwindigkeit.

save_repository.gd speichert ein v3-Kommandoprotokoll samt Plan und Vergleichszustand. Laden rekonstruiert ausschließlich gültige Kommandos und vergleicht das Ergebnis. Während eines Schlags bleibt der letzte stabile Stand erhalten. Eine temporäre Datei ersetzt den Hauptstand nach gesicherter Vorgängerkopie. v1/v2 nutzen weiterhin hole_checkpoint und main.gd. Die Übung hat keinen Speicherpfad.

## Historischer Stand bis 0.5.0

### Messbahn

Godot Standard und typisiertes GDScript. Die Messbahn nutzt eine ebene Simulation mit festem Takt von 120 Hz. Die Projektion in fairway.gd zeichnet Ball und Bahn schräg. Die Kamera verändert keine Kollisionsgeometrie. main.gd verbindet Regler und Aktionstaste mit dem Modell. hole.gd besitzt Position, Geschwindigkeit, Schläge, die gewählte Startausrüstung und die Bremsladung. Die typisierten Godot-Ressourcen in content/equipment/ enthalten die Kennung, den Anzeigenamen, die Ballfarbe und die Faktoren für Bande und Bremse. Die Auswahl gilt ab dem ersten Schlag bis zum Neustart. marker.gd verwaltet die versionsübergreifende Testmarke. Weder Shop noch Boss sind Bestandteil dieser Probe.

## Nächste Modulgrenzen

| Verantwortlicher Bereich | Eingabe → Ergebnis | Grenze |
|---|---|---|
| Eingabe und Kamera | Touch/Fokus/Maus/Pad → Richtung, Kraft, Bestätigen, Bremsen | Erst bei Bestätigung wird ein Schlag verbraucht. Projektion und Umkehrabbildung paarweise testen. |
| Bahnphysik | Weltkoordinaten + Zeitschritt → Kontakt, Ruhe, Loch | Einheiten dokumentieren, Grenzwerte per Seed/Toleranz testen. Gleiche Bankwinkel auf Windows und iOS messen. Bei dünnen Hindernissen Sweep gegen Segment oder Kreis. |
| Route und Run | Bahnresultat + Run-Seed → nächste Ziele und Budget | Zwei Folgeebenen vorausplanen. Zufallsströme für Route und Beute trennen. Die Kamera konsumiert keine Zufallszahlen. |
| Inventar, Fähigkeiten, Effekte | IDs + Ereignis → typisierte Änderungen | Nur registrierte Operationen. Einmalige Prämien anhand Ereignis-ID verbuchen. Inventar, Shop und Herausforderungen teilen eine Buchungsfunktion. |
| Gegner und Boss | Gefahrenzustand → sichtbare Telegraphie und Kollisionsziele | Verhalten erst nach Freigabe des spielerischen Modells. Bossziel vor Prämien und Niederlage auswerten. |
| Fortschritt und Saves | Version, Seed, Content-IDs, Runzustand → Snapshot | Versionsnummer, atomarer Ersatz, alte Version migrieren; fehlende IDs über explizite Migration behandeln. |
| Präsentation | Zustand/Ereignisse → Bild, Ton, HUD | Eigene lokale Effekte dürfen Regeln nicht ändern. UI-Fokus, Safe Area und Kontrast real testen. |

Neue Verzeichnisse entstehen mit dem ersten getesteten Anwendungsfall. Seiteneffektfreie Regeln stehen vor Editorwerkzeugen. Profilieren, bevor native Erweiterungen oder eigener Renderer erwogen werden.

## Chain Reaction

Run koordiniert Regel 5. Der gekapselte Speicher user://chain_reaction.v1 verwendet Container 5 und akzeptiert nur die Startwahl, bis zu acht shot2-Kommandos mit tickgenauen Aktionen und vier Entscheidungen. Alte Container bleiben getrennt. Nur stabile Übergänge werden geschrieben. Sandbox-Runden sind ausgeschlossen. HoleSimulation fragt dieselben Sweep-Flächen wie die Vorschau ab und überspringt entfernte IDs. Chain verwaltet Schlag- und Bahndaten, BuildEffects übersetzt die registrierten Regeln. [Details](MILESTONE_CHAIN_REACTION.md).
