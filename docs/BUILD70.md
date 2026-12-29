# Grafiktest 0.30.0

Hypothese – gerichtete Schatten, Steg und räumliche Landmarken machen den freien Durchgang und die Zielwahl leichter erkennbar. Persönlich prüfen, ob sich Boje und Hauptloch sofort unterscheiden lassen, die Messingseite auch beim Stoß links bleibt und Ball sowie Vorschau vor jeder Kante sichtbar bleiben.

## Seed 7029 · Gezeitenbucht

Godot 4.7.2, OpenGL Compatibility, Mesa llvmpipe unter Xvfb, 1100 × 510. Direkte Expeditionsansicht vor dem ersten Schlag. Der Patrouillentakt kann abweichen.

![Vorher, Build 69](build70/b69.png)
![Nachher, Grafiktest](build70/b70.png)

## Ausführung und Grenzen

- Lokaler Headless-Import und Start, 23 Python-Tests und Inhaltsprüfung bestanden. Godot-Suiten einschließlich Menü, Bucht, Steuerung und Wanderflut liefen durch. 48 Layouts, Routen in die Schrottküste, Bergung, Replay und Manipulationsschutz siehe tests/tide.gd.
- tests/coast.gd vergleicht zwei identische Seed-Paare (7029, 7061) mit der unveränderten B69-Simulation. Wedge tickweise einschließlich Höhe, Zonen und Ereignisse identisch. Drei Projektionspunkte mit Toleranz 1,5 px und Mindestbreite der Aktionsleiste bei 640 × 360, 780 × 360 und 640 × 480 bestanden.
- QA-Lab und Schlag-Replays bei 30/60/120 festen FPS bestanden, null Replay-Fehler. Touch-Sequenzen bestanden. Keine Messung von Frametimes, Safe Areas oder Hardware-Controllern auf iPhone 16 und iPad M1. Ziel 60 FPS. Abnahme von Klang und Grafik offen.
- Die Kamera hält wie bisher das ganze Feld im Blick. Die Abbildung der Tiefenachse übernimmt die Scherung der Zielsteuerung. Höhe wird um den Verkürzungsfaktor der orthografischen Kamera korrigiert. Gefällepfeile kennzeichnen Beschleunigung auf der Ebene. Die Zonen haben keine begehbare Unterbrücke. Kein zusätzlicher Physikkörper.
- Ein Mesh pro Zone plus animiertes Wasser und 2D-Overlay. Modellaufbau beim Zonenwechsel. Die Lautstärken und die Effektreduktion gelten für die laufende Ansicht. Trefferstern nach tatsächlichem Mehrfachschaden, keine separate Aussage zur Ursache des Bonus.
- Normalspiel nutzt club_bay.v4 und setzt offene ältere normale Expeditionen unter ihren Regeln fort. graphics70.v4 bleibt separat. Keine Übernahme von expedition.v4 aus dem alten Test.

[Asset-Manifest](art-direction/BUILD70-Manifest.md)

## Zusätzliche Vergleichsläufe

Für den direkten Vergleich wurde der Code von build69 (fd1ffe5) separat mit Godot 4.7.2 importiert. Je Seed 7029 und 7061 und je Schläger wurde eine frische Wanderflut mit Richtung Vector2(1, −0.12).normalized() und Kraft 0,93 gestartet. Die Textausgaben von Seed, Schläger, Ballposition, Höhe, Geschwindigkeit, Krabbenposition und HP, Aufprallzähler und Ereignissen waren über 1.248 Ticks bytegleich (cmp). Auch der Quellvergleich von Bay, Tide, Crab, Sweep, BayPad und PullAim zeigte keine Änderungen.

Ein mit dem alten Regelsatz erzeugter club_bay.v3-Spielstand nach einem Putter-Schlag wurde in Spielen fortgesetzt. Position und Regelsatz stimmten. Der anschließende Start des Grafiktests ließ die Prüfsumme der Datei unverändert. Pausenmixer und Schlagereignis wurden im selben Test geprüft.

Die vier PCM-Proben wurden dekodiert. Spitzen in dBFS vor dem Spielmixer lagen für Putter bei −5,09, Driver −1,49, Krabbentreffer −3,27 und Pickup −5,24. Der zehnsekündige Küstenloop erreichte −17,23. Eine Hörabnahme steht aus.

![Schrottküste nach Weiterziehen, Seed 69, 1024 × 768](build70/coast.png)

## Releaseprüfung

[GitHub Actions](https://github.com/BedleBanane10/golfgame/actions/runs/52619624024) hat Build und Veröffentlichung erfolgreich abgeschlossen. Die zwei Release-Dateien wurden erneut über die öffentlichen README-Links geladen. ZIP-Integrität und Info.plist (0.30.0, 70) stimmen. SHA-256 der IPA ist `c5b95f55cddf71d42a34b5a520c8b8a18c5509f35e93cfef2619fec500e7da1d`. Auch Build 69 bestand die Downloadprüfung und bleibt Latest.
