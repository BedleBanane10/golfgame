# Hafengrün · 2.5D-Testlauf · Build 60

Ausgangspunkt ist Build 59 (`c1d1b44`). Die Hypothese ist, dass Boden und Höhe im Flipperdock die Wahl zwischen Münzkette und Präzisionsstopp sichtbar und spielbar machen. Als Vergleich dienen das flache Flipperdock über **Neuer Run** und die Referenzschläge im Visual Lab. Die Abnahme verlangt je eine lochbare Linie mit dem Standardball ohne Fähigkeiten sowie den regulären Übergang zu Fund, Shop, Schleuse und Werft.

## Spieltest

1. **2.5D-Testlauf → Standardball** öffnen. Durch Ziehen zielen, loslassen und erst dann **Abschlag** drücken. Winkel und Kraft lassen sich mit den Reglern einstellen. Schräg nach oben entspricht einem negativen Winkel.
2. Für Holz und Münzen mit **−62° / 85 %** beginnen und mit **1,52° / 39 %** einlochen. Für Stein und Präzisionsfeld **−2° / 39 %**, danach **−17,94° / 73 %** verwenden.
3. Einen Fund wählen und den Shop öffnen. Zur Wiederaufnahme die App im Shop schließen oder aus dem Spiel ins Hauptmenü zurückgehen und **2.5D-Testlauf → Testlauf fortsetzen** öffnen. Auf der Holzroute stehen ohne Einkäufe zehn Münzen für den ersten Shop bereit.
4. In der 2D-Schleuse im türkis markierten Präzisionsfeld stoppen, dann einlochen. Auf der Werft lassen sich die Kisten über die obere Seite umspielen. Für eine separate Niederlagenprobe acht sehr kurze Schläge am Start ausführen.

## Simulation und Speicher

Der Run verwaltet Schläge, Energie, Ausrüstung, Preise, Belohnungen und Abschluss. Flipperdock behält die Banden, Bumper, Pickups und Präzisionszone an den bestehenden Positionen. Die Fahrfläche erhält ein Höhenprofil. Der 120-Hz-Schritt verwendet den Hangimpuls und die Rollwiderstände für Grün, Holz und Stein aus Build 59. Banden- und Lochkontakt folgen weiterhin den Chain-Reaction-Regeln. Sprungdauer und Interaktionen folgen der bestehenden Fähigkeit. Der Sprung folgt der animierten Erhöhung über dem Boden. Die Landungspraller des Visual Lab kommen auf dieser Bahn mit durchgehender Bodenfläche nicht zum Einsatz.

Der Pilot speichert in `user://dock_pilot.v1`. Der normale Run und das Spielerprofil haben eigene Dateien. Ein bereits gespeicherter Fund bleibt beim Fortsetzen gewählt. Die Wiederaufnahme während einer laufenden Ballbewegung lädt die letzte gespeicherte Ruhephase.

## Prüfstand

`tests/dock_pilot.gd` prüft beide Linien, Sieg und Niederlage, den ersten Einkauf, Wiederaufnahme im Shop und an der 2D-Schleuse, getrennte Speicher, die Energiekosten aller sechs Startfähigkeiten und die Zielhilfe gegen den tatsächlichen Schlag. Vier simulierte Viewports prüfen Touch-Zielen und separates Bestätigen sowie die Grenzen von Startmenü und HUD bei 640×360, 780×360, 640×480 und 1024×768. Native Ausführung und Frametimes auf iPhone, iPad und Windows sind offen.

Godot 4.7.2 wurde für Import, Start und alle 31 Godot-Suiten verwendet. 22 Python-Tests und die Inhaltsprüfung bestanden. Das gerenderte HUD wurde zusätzlich mit dem Desktop-Renderer bei 780×360 und 640×480 geprüft. Das Xogot-Projekt startet nach dem Import und meldet Build 60. Die Windows-Datei wurde als x86-64-PE geprüft. Die LiveContainer-IPA enthält die projekterprobte unsignierte ARM64-Laufzeit und den auf Build 60 geprüften Godot-Pack.

Visual-Lab-Szenentests und 2D-Referenzschläge bestanden bei 30, 60 und 120 FPS. Die zusätzliche Touch-Sequenz der 2D-Referenzbahn bestand bei 60 FPS.
