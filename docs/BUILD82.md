# Hafengrün · Build 82 · Test · Physikgefühl

Godot 4.7.2 · 0.42.0 · build82-physikgefuehl ab build81-physikstabilisierung (2bbc7f6). Expedition B69, Testprofil aim82-profile.v1 und graphics82.v4. Nur bay.feel82 zeichnet die Auswahl als physics-Kommando auf. Alte Replays nutzen weiter ihre ursprüngliche Simulation.

## Vier Geräteprüfungen

1. In der Pause zwischen Schlägen A · B81, B · Erdig und C · Arcade durchschalten. Mit Wiederholen dieselbe Ausgangslage herstellen und dann die Variante wechseln. A verwendet die alten Werte. B soll schneller landen, C stärker abfedern. Der Wedge soll höher und kürzer als der Driver fliegen. Kosten bleiben 1/2/3.
2. Von Süden unter die Brücke spielen, Wedge gegen die Decke, danach quer zum Pfeiler. Über die Westrampe aufs Deck und seitlich hinunter. Auf Hängenbleiben, Sprünge und unerwartete Beschleunigung achten.
3. Bei 1, 19 und 68 % Kraft ruhig halten, dann zoomen und drehen. Kontaktmarke und Ball vergleichen. Innerhalb der Ballprojektion darf die Spur verdeckt sein. Bei 0 % entfallen Linie und Schlag.
4. Auf 7029 und 7061 Bernstein und Muschel auf getrennten Wegen sichern. Wasserstrafe und Einlochen prüfen.

## Messung

Headless mit 120 Ticks/s auf der Ebene ab (51, 3) nach Süden bei 50 %. Je Zelle stehen Tick der ersten Landung, horizontales Tempo am Ende dieses Ticks, Gesamtweg und Tick des Stillstands. Reproduktion mit `godot --headless --script tests/contact82.gd`.

| Satz | Putter | Wedge | Driver |
|---|---|---|---|
| A | – / – / 5,50 / 84 | 84 / 11,16 / 15,26 / 143 | 48 / 21,39 / 23,66 / 160 |
| B | – / – / 5,50 / 81 | 64 / 11,66 / 13,41 / 120 | 37 / 22,30 / 21,70 / 145 |
| C | – / – / 5,51 / 88 | 81 / 12,70 / 16,50 / 154 | 46 / 24,60 / 28,17 / 187 |

Ein Lauf von `godot --headless --script qa/time82.gd` nach 120 Aufwärmticks ergab für Driver A 1,333 s simuliert und 1,334 s real. Gerätezeiten und sichtbare Ruhe der Linie bleiben offen.

## Kontakt und Darstellung

B81 beendet den Tick beim ersten Kontakt und findet bei einem Mittelpunkt im Pfeiler keine Normale. B82 nutzt dieselben Körper und denselben Radius 0,55 wie die Darstellung. Der Solver projiziert Überlappungen heraus, verarbeitet Restzeit mit bis zu 16 Versuchen pro Teilintervall und projiziert die Geschwindigkeit ohne Renormierung. Bei unauflösbarer Überlappung zwischen Bank und Pfeiler nach 32 Korrekturen wird der Mittelpunkt in den freien Durchgang versetzt. Das ist eine sichtbare Notkorrektur für ungültige Startlagen. Die Geländeauflage folgt weiterhin dem Höhenfeld unter dem Mittelpunkt.

Die Regression startet unter anderem im Pfeiler bei (30, 21,12) und direkt an der Unterseite bei (32, 23). Fünf Startlagen je Satz mit je drei Schlägen prüfen Abstand, Tickvorschau und Stillstand. Die Anzeige erhält den Kontakt vor dem Restweg. Gleiche Bahn, Kameratransformation, Ballposition und Linienvariante verwenden dasselbe Mesh. Kamerabewegung und veränderte Krabbenkontakte können die Projektion weiterhin ändern.
