# Produktionsauftrag · Gezeitenbucht 01

**Entscheidung für das Projektmanagement** · Den ersten Prototyp im Grafiktest isolieren. Die persönliche Rückmeldung zum vorhandenen Build 70 vor dem nächsten spielbaren Export auswerten. Bis Kameraführung und Gebietsdichte bestätigt sind, nur eine kurze Strecke ausarbeiten. Die Nummer des nächsten Builds vergibt das Projektmanagement.

## Ausgangspunkt und Hypothese

Die Dokumentation von Build 70 beschreibt eine Gesamtfeldkamera, planare Gefällefläche, prozedurale Modelle und bestehende Icons und Sounds. Build 69 bleibt die stabile Referenz. Der Entwurf mit Grotte und zwei Ebenen ist weiterführend. Eine echte Unterführung erfordert einen eigenen Geometrie- und Physikauftrag.

Hypothese für den ersten Versuch: Mit weicher Ballverfolgung und ruhigeren Materialien können Spieler die nächste Gefahr rechtzeitig erkennen und nach einem Abpraller die Ballrichtung besser einschätzen. Vergleich mit demselben Seed 7029, derselben Wedge-Eingabe und derselben Bildschirmgröße im bisherigen Grafiktest. Gegenprobe mit 7061. Die Konzeptbucht illustriert das Zielbild, sie ist kein versprochener Seed.

## Auftrag an Entwicklung und Art Direction

1. **Referenz sichern.** Gleichen Schlag in Build 70 aufnehmen. Kamera, Zielvorschau, Schlagereignisse und Framezeiten dokumentieren. Bestehende getrennte Profile und den normalen Modus erhalten. Keine Übernahme von Testdaten.
2. **Kamera vor Detailarbeit.** Mit vorhandenen Flächen A/B/C2 und C1 als Sicherheitsansicht testen. Gemeinsame Projektion für Welt, Ball, Vorschau, Touch und Trefferfeedback. Abpraller ohne Blicksprung. C3 erst nach stabiler Verfolgung. Keine neue Kollision aus dekorativen Modellen.
3. **Ein Motiv ausarbeiten.** Gras-Sand-Übergang, Fels, flaches Wasser, Steg und einen Pegel mit derselben Lichtquelle ausstatten. Bestehende Tide anzeigen. Wo der Generator keine alternative Route anbietet, keine scheinbare Abkürzung malen. Erhöhten Ersatzweg separat mit Game Design planen.
4. **Eine Begegnung.** Schrottkrabbe mit Seilwinde, Warnung, Stoß, Panzer- und Schwachstellentreffer. Trefferwinkel und Schadenswerte aus dem Ereignis übernehmen. Anschließend genau einen vorhandenen Fundtyp visualisieren. Kein zweites Gewähren der Belohnung.
5. **Rückmeldung und Leistung.** Kontinuierliche Ausdauer und Energie, Zielstart und Kraft prüfen. Die drei neuen Klangskizzen gegen vorhandene Sounds probehören. Bestehendes Audio bis zur Hörabnahme erhalten. Keine Titelmusik als Dauerschleife über der Expedition.

## Prüfliste für Felix · fünf Situationen

| Test | Beobachtbare Abnahme |
|---|---|
| Abschlag am Ufer | Leuchtturm und Boje eindeutig. Der erste Punkt der Vorschau bleibt sichtbar. Kein Zielkreis nach Loslassen. |
| Fahrt zur Kante | Ball und Bodenschatten bleiben zugeordnet. Die erste Gefahr ist vor dem Kontakt sichtbar. Kein freier Blick in versteckte Bereiche. |
| Abpraller bei der Krabbe | Blick bleibt stabil. Weltlinke Messingseite stimmt mit Trefferzone überein. Ohne Ton sind Warnung, Panzer und Schwachstelle unterscheidbar. |
| Gezeitenwechsel | Offene und gesperrte Wege stimmen mit der Simulation überein. Schaum und Pegel vermitteln die Veränderung. |
| Fund und Rückkehr | Fund genau einmal gezählt. Auf beiden Geräten bleiben HUD und Bedienung frei. Wechsel aus dem Testprofil verändert den normalen Spielstand nicht. |

## Lieferumfang und Verantwortung

- Game Design bestätigt Gebietsdichte, Gefahren, Tide-Regeln und erlaubte Abkürzungen. Projektmanagement bestätigt die Grenzen für Geometrie, Speicher, Texturen und Partikel nach Messung.
- Art Direction liefert zunächst eine Materialprobe, Krabben-Schlüsselposen und eine HUD-Ansicht in echter Zielgröße. Für jedes Modul ID, Ursprung, Ausrichtung, Grundfläche, Höhenprofil, zulässige Drehungen, Anschlusspunkte und Kollisionsquelle aus dem bestehenden Modulvertrag dokumentieren. Pixel-Sprites mit einheitlichem Raster, Fußpunkt und nächstem Nachbarn testen.
- Entwicklung vergleicht Simulationsereignisse und Replays mit den bestehenden Tests in tests/coast.gd und tests/tide.gd. Projektion bei 640 × 360, 780 × 360 und 640 × 480 erneut prüfen. Bei Abweichung zuerst Kamera und Projektion isolieren.
- QA erfasst auf iPhone 16 mit Touch und iPad Pro 11 Zoll M1 mit Controller je denselben Durchlauf. Median und 95. Perzentil der Framezeit, Spitzen bei Kontakt und Tide sowie Speicher vor und nach dem Lauf protokollieren. Ziel 60 FPS, rund 16,7 ms pro Bild. Keine Gerätemessung in diesem Dokument.
- Abgabe mit Vorher/Nachher-Aufnahme, Messwerten, bekannten Grenzen und getrenntem Testprofil. Für einen späteren spielbaren Build gelten IPA- und Release-Regeln des Projekts. Diese Übergabe ändert keine Laufzeitdateien.
