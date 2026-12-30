# Entdeckungskamera · Build 71

Felix gefiel B70 grundsätzlich, technische Probleme sind ihm nicht aufgefallen. Die neue Ansicht soll die nächste Gefahr zeigen und den weiteren Weg nach und nach freigeben. Für die Abnahme müssen Ball, Schatten und Landung verständlich bleiben und die Kommandos dieselben Ergebnisse liefern.

## Vergleich in der Gezeitenbucht

| Seed und Moment | B70 Gesamtfeld | B71 Ballkamera |
|---|---|---|
| 7029 Ziel | ![Gesamtfeld](build71/b70/7029-0.png) | ![Ziel](build71/b71/7029-0.png) |
| 7029 vor der Wand | ![Flug alt](build71/b70/7029-115.png) | ![Flug neu](build71/b71/7029-115.png) |
| 7029 Landung | ![Landung alt](build71/b70/7029-157.png) | ![Landung neu](build71/b71/7029-157.png) |
| 7061 Ziel | ![Gesamtfeld](build71/b70/7061-0.png) | ![Ziel](build71/b71/7061-0.png) |
| 7061 vor der Wand | ![Flug alt](build71/b70/7061-115.png) | ![Flug neu](build71/b71/7061-115.png) |
| 7061 Landung | ![Landung alt](build71/b70/7061-157.png) | ![Landung neu](build71/b71/7061-157.png) |

Godot 4.7.2, Linux, Xvfb, OpenGL Compatibility mit Mesa llvmpipe, direkte Ansicht 640 × 360, Audio Dummy. Basis build70 b199703 inklusive PR 22 und 23. Kein Unterschied zum Tag v0.30.0-build.70 in app oder project.godot. Aufnahmen vor und nach dem Umbau. Zum Wiederholen im importierten Projekt mit Grafikdisplay und leerem Testprofil ausführen. Für die interne Gesamtansicht zusätzlich OVERVIEW=1 setzen.

```sh
mkdir -p /tmp/coast71
TRACE_DIR=/tmp/coast71 godot --audio-driver Dummy --disable-render-loop --fixed-fps 120 --script qa/discovery.gd
```

Je frische Expedition ohne Wartekommando, Wedge, Vector2(1,-0.12).normalized(), Kraft 0,93. Ein Spieltick pro Schritt. Lokale Pixel im Spielfeld ab dessen linker oberer Ecke. Der Ballmittelpunkt liegt um 5 px plus projizierte Höhe über dem Schatten.

| Seed | B70 | B71 | Vergleich |
|---|---|---|---|
| 7029 | [TSV](build71/b70/7029.tsv) | [TSV](build71/b71/7029.tsv) | Start und 279 Ticks identisch in Spalten 1–7 |
| 7061 | [TSV](build71/b70/7061.tsv) | [TSV](build71/b71/7061.tsv) | Start und 279 Ticks identisch in Spalten 1–7 |

- **Überrollen optisch nachvollziehbar.** Start (10, 27). Bei Tick 123 liegt der Ball bei (44,07248 / 22,91132) auf Höhe 2,83925 über der Wand von 2,6. Bei Tick 127 ist er auf der abgewandten Seite noch innerhalb der Kontaktbreite und bereits unter der Oberkante. Der Sweep löst beim Entfernen keinen Stoß aus. Landung bei Tick 157 (53,38562 / 21,79375), Ruhe bei Tick 279 (62,74608 / 22,66143). Beide Seeds ohne Wandstoß, Fund oder Ereignis in bay.
- **Kante.** Die Wand beginnt bei (44,19). Felsbreite 2 und Ballradius 1 ergeben den Kapselradius 2. Beim Putt ab x=39 mit Kraft 0,85 passiert y=16,9 die Kante, y=17,1 und 23 prallen ab. Kein Durchrollen am Boden reproduziert. Der gezeichnete Ball hat einen festen Pixelradius, daher bleibt optische Überdeckung je Zoom möglich.
- **Zielhilfe.** Kein vorzeitiges Simulationsende reproduziert. Alle acht Ticks und am Endpunkt stimmen Vorschau und unbeeinflusster Schlag überein. Sehr lange oder steile Wege können über den Bildausschnitt hinausreichen. Bremse und Schub verändern die spätere Bahn. Driver trifft bei 7029 die Krabbe in Tick 27 ohne Wandstoß, bei 7061 in Tick 139 mit einem Wandstoß im Lauf.
- **Darstellung.** Gleiche Neigung und Scherung, begrenzter Vorausblick, zusätzlicher Abstand bei Wand und Krabbe. Ruhige Kamera in der Pause reduziert den Vorausblick und hält die Zielweite konstant. Einstellung für die laufende Ansicht. Keine neuen Kollider, Geheimnislogik, Materialien oder Audioassets.

## Prüfung

Godot-Import und Start, alle 38 Skripte unter tests mit --headless --fixed-fps 60 --script, Python unittest discover -s tools/tests (23), Inhaltsprüfung, Labor und Schlagreplay bei 30/60/120 sowie Touchsequenzen. coast.gd prüft Randpunkte, Zoom, Flug, ruhige Ansicht, kurzen Putt und inverse Touch- und Stickrichtung bei 640 × 360, 780 × 360 und 640 × 480. Maximal 0,000261 px Abweichung zwischen Camera3D und Overlay im Rechentest. tide.gd prüft 1.024 Seeds, 48 Layouts, Referenzschläge sowie Bremse und Schub einzeln bei Tick 10 mit Replay.

Separater Menütest mit temporärem Benutzerverzeichnis. club_bay.v3 nach Putt fortgesetzt, Prüfsummen von v3 und graphics70.v4 nach Öffnen und Pausieren von graphics71.v4 unverändert. Keine Migration. Nur ein Testzugang. Bei 640 × 360 im Hafen 616 × 195 Spielfeld im Zielzustand. Seitenrand je 12 px.

LiveContainer über python3 ci/livecontainer.py --build 71 mit geprüfter unsignierter ARM64-Laufzeit aus Build 42 und neuem iOS-Paket. Kein neuer Xcode-Binärbau. Keine belastbaren Framezeiten, Speicher- oder Hörmessungen. Auf iPhone 16 quer und iPad Pro 11 M1 fehlen Median, p95, Kontaktspitzen, späte Flut, Speicher vorher/nachher und Bedienprüfung.

## Persönliche Abnahme

1. An der Nordkante auf freie Passage, Vorschau und Abprall achten.
2. Kurzen Putt und hohen Wedge mit Schatten und Landung vergleichen.
3. Nach Krabbentreffer die Richtung verfolgen und „Ruhige Kamera“ ausprobieren.
4. Boje und Leuchtturm beim Annähern unterscheiden.
5. HUD mit Touch und Controller prüfen, pausieren und zum normalen Profil zurückkehren.

Für die spätere Probe nach Art Bible v2.0 eignet sich Seed 7029 vom Krabbenrevier über den nördlichen Stegkopf zum Sand am Gefälle (x 18–55, y 14–29). Hier lassen sich Gras, Stein, Holz und Sand, die linke Messingseite, Warnung und Kontaktklang sowie HUD-Kontrast in derselben Fahrt beurteilen.
