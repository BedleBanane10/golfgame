# Architektur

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
