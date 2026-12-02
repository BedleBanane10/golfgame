# Architektur

## Heute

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
