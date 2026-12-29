# Wanderflut · Build 69

Build 68 ist persönlich abgenommen. Die normale Expedition nutzt bay.v3 in club_bay.v3. Eine laufende alte Clubrunde bleibt auf v1/v2 bis zum Ende. Der frühere Teststand expedition.v3 bleibt separat und über Bay.replay lesbar. Der einzige Testmodus verwendet expedition.v4. Die Wanderflut verschiebt die Zugänge zwischen Expeditionen ohne Zeitdruck.

## Persönliche Prüfung

1. Nordweg und Steg mit der normalen Bucht vergleichen. Ist die freie Passage samt Zielhilfe zu erkennen?
2. Zwei Testläufe vergleichen. Bleiben Muscheln, Krabben und Upgrade auf Gras, Sand und Holz gut sichtbar?
3. Am Leuchtturm weiterziehen und Upgrade wählen. Nach einem Menüwechsel Fundorte und Golfbag prüfen.
4. An der Schrottküste die sichere Boje mit der Bergung eines einzelnen Funds bei Erschöpfung vergleichen.

Erst nach persönlicher Abnahme folgt der grafische Vertical Slice in Build 70.

## Modul- und Assetvertrag

app/tide.gd erzeugt aus dem Seed per eigener RNG je Zone drei kombinierbare Varianten für Durchlass, Gefälle und Fundverteilung. Ein einzelnes randständiges Hindernis lässt eine Querpassage zwischen den beiden Hälften frei. Bei ungültigen Abständen oder Nähten greift die Kombination 0/0/0. Haupt- und Nebenloch bleiben fest. Es gibt keine frei gestreuten Hindernisse.

Jede Instanz führt eine stabile Asset-ID tide.<Typ>.v1, ein Rect2 in Spielfeldkoordinaten, Pivot oben links, Orientierung 0 Grad, erlaubte Rotationen [0], Terrain-Tags und absolute Verbindungssockel. grass, pier, sand, grade und cache schließen von West nach Ost aneinander an. rock liegt als Hindernis auf dem Steg und besitzt keine Durchgangssockel. Grundhöhe 0, Steghindernis 2,6 bzw. 3,4. Das Gefälleprofil referenziert die bestehende Beschleunigungsfläche, ohne zusätzliche vertikale Ballphysik.

app/tide_art.gd ordnet IDs lokale Platzhalterfarben und Zeichenroutinen zu. bay_board.gd projiziert dieselbe Zone mit ihren Höhen und Objekten. Kollision bleibt in Bay/Sweep. Gräser nutzen einen getrennten Art-Seed. Für Build 70 Zeichenroutinen gegen projizierte Assets mit gleichem Pivot und Footprint tauschen. Art Bible und externes Paket waren im Arbeitsbereich nicht verfügbar. Ein Abgleich mit deren Manifest steht aus.

bay.v4 speichert beide konkreten Zonen, Seed und Kommandos. Beim Laden muss die rekonstruierte Konfiguration übereinstimmen. Künftige Generatoränderungen benötigen eine neue Version. Gegner-IDs sind zonenbezogen. Fund-IDs verwenden den Ressourcenschlüssel vor dem optionalen Doppelpunkt und einen Instanzsuffix. Die erste Muschel behält ihre alte ID. Kein festes Transportlimit.

## Nachweise

Godot 4.7.2, Headless-Import und Start. 36 bestehende Skripte unter tests/ mit --headless --fixed-fps 60 --script bestanden, dazu tests/tide.gd. Ein zusätzlicher Menütest stieß auf einen lokalen Zwischenstand mit überholten Sockeln. Dieser wurde geschützt. Mit frischem Profil und anschließendem Wiederladen bestand der Menütest zweimal. 23 Python-Tests, Inhaltsprüfung, Touch-Sequenzen sowie Lab und Schlagreplay bei 30/60/120 FPS bestanden.

Seeds 0–1023 zweimal generiert, 48 unterschiedliche Zonenkonfigurationen. Geometrischer A*-Test mit gesperrtem Steg für beide Ausgänge, Funde und Upgrade. Separater Simulationslauf für 69, 70 und 1234 ohne Versetzen des Balls mit Wedge 100 % Richtung (51,10), Driver 48 % zum Leuchtturm, Weiterziehen, Energiezelle, Driver 77 % Richtung (61,4) zur Boje. Alle drei sicherten Bernstein. Replay und Ablehnung veränderter Konfiguration geprüft. Seeds werden im Testskript gesetzt, im Spiel zufällig gewählt.

GOLF_PACK_ONLY=1 python3 ci/livecontainer.py --build 69 verwendet die geprüfte ARM64-Laufzeit von Build 42 und Godots iOS-Paketexport. Archiv, Metadaten und Start des Datenpakets geprüft. Kein neuer Xcode-Build. Vorschau erzeugt die Konfiguration erneut. Geräte-Frametimes, echte Controller, Touch und Lesbarkeit sind offen.
