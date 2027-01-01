# Hafengrün · Build 77 · Test · Erkundungsgrundlage

Godot 4.7.2, Version 0.37.0. Ausgangspunkt build76-camera bei c672bc8. Persönlich freigegeben bleibt B69. Der einzige Testzugang verwendet aim77-profile.v1 und graphics77.v4. Der neue Regelsatz bay.explore77 rekonstruiert die Karte vor dem Replay. bay.camera76 und bay.v4 behalten ihre eigenen Grenzen. Es gibt keine automatische Profilübernahme.

## Umgesetzt

- Vorhersage aus der Zustandskopie des Wiederholungsmodus. Die Linien B und C verwenden ein tiefengeprüftes 3D-Band, A bleibt die Vergleichsansicht. Creme und Türkis laufen zum Ende aus. Ein Fragezeichen markiert Krabbenkontakte. Die Patrouille bewegt sich beim Zielen weiter. Die Vorschau aktualisiert sich alle sechs Warteticks. Spätere Bremse und Schub sind nicht vorhersehbar.
- Bei Wasserberührung am Boden geht der Ball zum letzten ruhenden Abschlagort zurück. Die Kosten bleiben. Ein Flug über die Einbuchtung kann das gegenüberliegende Ufer erreichen. Das Wasser ist vorläufig eine Flächenprüfung ohne Gezeiten. Die Felssperre hat die bekannte Kollisionshöhe. Leuchtturm und Boje markieren Ausgänge.
- Zwei Finger gemeinsam bewegen zum Schwenken und Neigen, Abstand ändern zum Zoomen. L3 halten und den rechten Stick vertikal bewegen. R3, Doppeltipp aufs Auge oder Kamerarücksetzung stellen den Standard wieder her. 65–160 % sind Testwerte. Die Sichtprüfung zur Felssperre berücksichtigt die veränderte Distanz.
- Die Gezeitenbucht bay.estuary.v1 verbindet zwölf benannte Modulinstanzen. Vom Wiesenstart führen zwei Wege am Fels im Hafen vorbei über Sand zum östlichen Ufer. Die Boje liegt am oberen Weg. Zwischen den östlichen Einschnitten liegt die optionale Muschel shell.v1:bay1. Beide Wege erreichen den Leuchtturm. Bestehende Krabbe bay/crab/0, Vorrat, Fähigkeiten und Ausdauer bleiben aktiv. Gras, Sand, Holz und Stein nutzen die bisherigen Materialien und Regeln. Die Gestaltung ist ein erster Geometrietest für Art Bible v2.0.
- Die Pausenhilfen aus B76 bleiben verfügbar. Wiederholen, Ball- und Gegnerreset sowie unbegrenzte Ressourcen sperren Speichern und Belohnungen für die Runde.

## Prüfen

tests/explore77.gd prüft für 7029 und 7061 insgesamt 180 Schläge tickweise bis zum jeweiligen Vorschauende, Rücksetzung, Kosten, Wasserüberflug, Replay und Putterwege. tests/camera76.gd hält den historischen Vergleich und prüft Fingerwechsel, Stick und Zoom. tests/coast.gd und tests/tide.gd decken Projektion und bisherige Kartengenerierung ab.

Auf iPhone und iPad die Linien A bis C bei kurzen Putts, an der Felswand und beim Wedge über die Küste vergleichen. Der Ball soll sichtbar bleiben, die Linie am Ball beginnen und hinter Stein verschwinden. Prüfen, ob beide Wege ohne Kartenübersicht erkennbar sind. Der zusätzliche Meshaufbau und die Zustandskopien können Framezeit kosten. Echtes Multitouch, Xbox-Hardware, LiveContainer, Median und p95 sind offen.

## Lokale Ergebnisse

- Headless-Import und Start mit Godot 4.7.2, 40 Godot-Suiten bei 60 FPS, 23 Python-Tests und zwei Inhaltsdefinitionen bestanden.
- qa/lab.gd und qa/shots/replay.gd bei 30, 60 und 120 FPS, qa/shots/touch.gd sowie qa/chain_runs.gd mit 20 random ausgeführt. Keine Replay-Fehler.
- Alle 180 Vorschauvergleiche bestanden. Die beiden direkten Putterwege zum Leuchtturm und die Bojenroute lassen je nach Seed drei bis sechs Ausdauer übrig. Der Umweg zur Muschel und zurück zum Hauptausgang gelingt mit zwei verbleibenden Punkten. Im historischen Vergleich B76 gegen die früheren Regeln bleiben die 22 bekannten Abweichungen erhalten, davon 18 an der Küste.
- GOLF_PACK_ONLY=1 python3 ci/livecontainer.py --build 77 prüfte die unsignierte ARM64-Gerätelaufzeit und das Archiv. Das extrahierte Golf.pck startete lokal mit GOLF_PROBE_READY 0.37.0 · Build 77.
