# Gezeitenbucht · Produktionsauftrag 3.0

[Art Bible](Art_Bible.md) · [B80](../../BUILD80.md) · [Projektstand](../../PROJEKTSTATUS.md)

**Ziel** ist ein zusammenhängender, wiederholbarer Abschnitt vom Abschlag über die Stegkreuzung zum Strand. Die Grotte dient zunächst als separate Lichtstudie. Bewegungsregeln, Steuerung, Spielstände und stabile Expedition schützen. Die Art Bible erteilt keine Freigabe für einen spielbaren Build.

## Reihenfolge

1. **Entwicklung und QA** reproduzieren das Verschwinden der Linie beim ersten Zielen, das ungewohnte Fluggefühl und die fehlerhafte Brückenkollision. Vor jeder optischen Änderung Seed, Schlag, Kamera und Kontaktfolge sichern. Sichtmesh und Kollisionsflächen gemeinsam einblenden. Eine Abweichung zwischen beiden blockiert die Abnahme des betreffenden Abschnitts.
2. **Art Direction** erstellt parallel ein kleines Set aus Rasen, Sand, geschichtetem Fels, Holz, Wasser mit Schaum, einer Blütengruppe, Bernstein, vier Krabbenansichten und HUD. Über Kopf- und Seitenansicht dieselben Materialien und Maßstäbe verwenden.
3. **Gemeinsamer Test** vergleicht dieselbe Schlagfolge vor und nach dem Austausch. Erst bei verständlicher Wegwahl, korrekter Sicht und gemessener Leistung die Umgebung erweitern.

## Fünf Prüfungen

| Situation | Durchführung | Erwartung |
|---|---|---|
| Start | Neu starten und sofort mit Touch oder Stick zielen. Zoom wechseln. | Vorschau ab Ballmitte, Kraft und Kosten sichtbar. Keine Löcher im Gras. |
| Kuppe | Rampe langsam und schnell putten, dann Driver und Wedge bei gleicher Kraft vergleichen. | Abheben und Landung stimmen mit Simulation, Schatten und Vorschau überein. |
| Kreuzung | Oben quer abrollen, unten in beide Richtungen durchspielen und Kamera drehen. | Kein unsichtbarer Stoß. Bernstein oben und Ball unten bleiben räumlich getrennt. |
| Küste | Mit allen drei Schlägern Wasser erreichen, danach Krabbe hinter Fels beobachten. | Kontakt vor Rücksetzung, keine schwebenden Spritzer, korrekte Verdeckung und Blickrichtung. |
| Ziel | Auf 7029 und 7061 den Rand des Fangbereichs innen und außen anspielen. | Runder Schacht, verständlicher Fangbereich und Ergebnis nach dem Versinken. |

**Zusätzliche Lichtprobe** mit stillstehendem Ball am Übergang Sonne/Schatten. Auf hellem Sand und dunklem Fels müssen Ball, Warnsignal und Linie auch mit reduzierten Effekten erkennbar bleiben.

## Übergabe

- Game Design bestätigt Wegwahl, Gefahren und Sammlerbedingungen. Projektmanagement legt Assetbudgets nach Messung fest. Für Physik und Replay die Prüfungen aus [flight80.gd](../../../tests/flight80.gd) einbeziehen.
- Art Direction liefert zunächst eine Materialprobe, Krabben-Schlüsselposen und eine HUD-Ansicht in echter Zielgröße. Für jedes Modul ID, Ursprung, Ausrichtung, Grundfläche, Höhenprofil, zulässige Drehungen, Anschlusspunkte und Kollisionsquelle aus dem bestehenden Modulvertrag dokumentieren. Pixel-Sprites mit einheitlichem Raster, Fußpunkt und nächstem Nachbarn testen.
- Entwicklung vergleicht Simulationsereignisse und Replays mit den bestehenden Tests in tests/coast.gd und tests/tide.gd. Projektion bei 640 × 360, 780 × 360 und 640 × 480 erneut prüfen. Bei Abweichung zuerst Kamera und Projektion isolieren.
- QA erfasst auf iPhone 16 mit Touch und iPad Pro 11 Zoll M1 mit Controller je denselben Durchlauf. Median und 95. Perzentil der Framezeit, Spitzen bei Kontakt und Tide sowie Speicher vor und nach dem Lauf protokollieren. Ziel 60 FPS, rund 16,7 ms pro Bild. Keine Gerätemessung in diesem Dokument.
- Abgabe mit Vorher/Nachher-Aufnahme, Messwerten, bekannten Grenzen und getrenntem Testprofil. Für einen späteren spielbaren Build gelten IPA- und Release-Regeln des Projekts. Diese Übergabe ändert keine Laufzeitdateien.
