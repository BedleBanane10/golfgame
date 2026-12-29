# Laufzeitassets 0.30.0

Ergänzung zum unveränderten Asset_Manifest.csv im Art-Paket. Alle Pfade relativ zu app/coast. Konzeptbilder bleiben Referenzen.

| Familie | Quelle und Zuordnung |
|---|---|
| env.grass_flat, sand_shore, pier_flat, cliff_straight, foliage_cluster | shore.gd erzeugt Flächen, Planken, Ufersteine und Pflanzen. tide.grass, sand, grade, cache und pier übernehmen Rechtecke und Orientierung aus Tide. tide.rock übernimmt die Wandhöhe. Pivot, Sockel und Tags siehe BUILD69. Bewuchs außerhalb der Spielgrenzen ist rein dekorativ. |
| env.lighthouse_main, buoy_exit, hole | shore.gd setzt die Modelle hinter die Ausgänge. board.gd zeichnet den Rand mit Fangradius 3,5 am exakten Ziel. |
| env.water_surface, shore_foam | waves.gdshader und board.gd, ohne Strömung oder Kontaktregel |
| scrap_crab.v1, env.ball, vfx.* | Neue Pixelzeichnung und Partikel in board.gd. Uhr, Warnung, Stoß, Schaden, Niederlage, Fund, erfolgreiche Aktionen und Landung aus dem Spiel. Keine importierten Konzeptframes. |
| icon.* | icons/ enthält die 16 PNG-Prototypen. Schläger, Fähigkeiten, Energie, Zelle und Ressourcen im Test. Goldkern als gezeichneter Marker. |
| sfx.putter, driver, crab_hit, pickup | Gleichnamige WAVs aus dem Paket. Tonhöhenvarianten für Wedge, Fähigkeiten, Landung, Warnung, Stoß, Treffer und Ausgang. |
| sfx.coast_ambience | surf.wav, zehn Sekunden gefiltertes und moduliertes Rauschen, mono 22050 Hz. Keine Musik. |

Rampen, Gezeitenbecken und erhöhte Brücken bleiben für passende Simulationsmodule offen. Die Modelle entstehen in Godot zur Laufzeit.
