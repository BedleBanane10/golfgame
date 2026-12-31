# Hafengrün · Build 73 · Test · Kamera und Immersion

[Video · Wedge 7029, 2,33 s](build73/7029.mp4) · [Messdaten](build73) · [B72](BUILD72.md)

**Hypothese** · Die tiefere Sicht und der freie obere Bildrand machen die nächste Gefahr und die Landschaft früher erkennbar. Die Kamera soll kurze Richtungswechsel ignorieren und beim Zielen horizontal stehen bleiben. Die persönliche Abnahme steht aus.

## Vergleich

Godot 4.7.2, Linux, Xvfb, Mesa llvmpipe, OpenGL Compatibility, 640 × 360. Gleicher Ablauf wie B72 mit Wedge, Richtung (1, −0,12) normiert und Kraft 0,93. Die Warnsituation fünf Einheiten westlich der Krabbe ist gestellt. Die Aufnahmen verwenden die isolierte Spielansicht. Im Hafen gelten zusätzlich das Menütheme und die sicheren Ränder der Bedienelemente. Die Deckkraft der Schaltflächen wurde nach der Aufnahme angepasst.

| Seed und Phase | B72 | B73 |
|---|---|---|
| 7029 · Ruhe | ![B72 Ruhe](build72/b72/7029-idle.png) | ![B73 Ruhe](build73/7029-idle.png) |
| 7029 · Zielen | ![B72 Zielen](build72/b72/7029-0.png) | ![B73 Zielen](build73/7029-0.png) |
| 7029 · Flug | ![B72 Flug](build72/b72/7029-115.png) | ![B73 Flug](build73/7029-115.png) |
| 7029 · Landung | ![B72 Landung](build72/b72/7029-157.png) | ![B73 Landung](build73/7029-157.png) |
| 7029 · Rollen | ![B72 Rollen](build72/b72/7029-190.png) | ![B73 Rollen](build73/7029-190.png) |
| 7029 · Kampf | ![B72 Kampf](build72/b72/7029-combat.png) | ![B73 Kampf](build73/7029-combat.png) |
| 7061 · Ruhe | ![B72 Ruhe](build72/b72/7061-idle.png) | ![B73 Ruhe](build73/7061-idle.png) |
| 7061 · Zielen | ![B72 Zielen](build72/b72/7061-0.png) | ![B73 Zielen](build73/7061-0.png) |
| 7061 · Flug | ![B72 Flug](build72/b72/7061-115.png) | ![B73 Flug](build73/7061-115.png) |
| 7061 · Landung | ![B72 Landung](build72/b72/7061-157.png) | ![B73 Landung](build73/7061-157.png) |
| 7061 · Rollen | ![B72 Rollen](build72/b72/7061-190.png) | ![B73 Rollen](build73/7061-190.png) |
| 7061 · Kampf | ![B72 Kampf](build72/b72/7061-combat.png) | ![B73 Kampf](build73/7061-combat.png) |

## Kamera und Darstellung

Nach dem Bildvergleich mit 55° und 21 Einheiten beim Zielen nutzt B73 vertikal 56° und 22 Einheiten für den langen Zielzug. In Ruhe liegt die Ballmitte bei rund 68 % der Bildhöhe. Ruhe 20° bei Abstand 13, kurzer Zielzug 32° bei 16, langer Zielzug 37°, Rollen 18°, Flug bis 31°, Kampf 36°. Die Sichtprüfung gegen das Wandsegment hält den Eingriff mit 44° noch 0,24 s. Die ruhige Option hält die Richtung bei 32°.

Die Drehrichtung folgt zunächst dem Schlag, nach 0,46 s der gefilterten Bewegung. Das Nachführen beginnt über 12° Abweichung und endet unter 4°. Der Ball hat eine matte Kugeloberfläche mit per Shader simulierten Vertiefungen, Bewegung um die Rollachse und mindestens 7,5 Pixel Darstellungsradius am Boden. Die Simulation bleibt unverändert. Nur die Bucht von 7029 erhält zusätzliche Ufergruppen, Sandflecken und ferne Klippen. Die Spielfeldgrenze bleibt rechteckig.

## Reproduktion

Im importierten Projekt auf einem Grafikdisplay mit leerem QA-Profil ausführen. Das Video enthält jedes vierte Simulationsbild ohne Ton. Die Ausgabe mit fester Zeitschrittweite erlaubt keine Aussage über Geräte-Frametimes.

```sh
mkdir -p /tmp/coast73
TRACE_DIR=/tmp/coast73 COAST_VIDEO=1 godot --audio-driver Dummy --disable-render-loop --fixed-fps 120 --script qa/discovery.gd
ffmpeg -framerate 30 -i /tmp/coast73/frame%03d.png -c:v libx264 -pix_fmt yuv420p -crf 17 /tmp/coast73/7029.mp4
```

Für 7029 und 7061 stimmen die ersten sieben TSV-Spalten für Tick 0 bis 279 mit B72 überein. Die Spalten für Schatten und Ball sind Bildkoordinaten. B73 projiziert die echte Kugelmitte. Der Wedge landet bei Tick 157. Die maximale Abweichung bei der Rückprojektion blieb im Kameratest unter 0,001 Pixel.

## Geräteabnahme

1. Testmodus mit frischem Stand bei 7029 öffnen. Küste und nächste Gefahr ohne verdeckten Ball erkennen. Nach Abschluss wechselt „Neue Bucht“ zwischen 7061 und 7029.
2. Mit Touch und Stick zielen. Kraft und abgezogene Ausdauer mit der Vorschau vergleichen. Der Schläger bestimmt die Kosten.
3. Kurzen Putt und Abpraller mit der ruhigen Option vergleichen. Keine Drehung beim kurzen Putt.
4. Im Flug Ball, Schatten und Landung auf Sand prüfen. Weite Zielpunkte können außerhalb des Bildes liegen.
5. Im Kampf Messingseite und Warnkreis prüfen, Bremse und Schub testen. Zum Normalprofil zurückkehren und den bisherigen Stand fortsetzen.

B69 bleibt Latest. Der Test verwendet immersion73-profile.v1 und graphics73.v4 ohne Migration. Keine Abnahme auf iPhone oder iPad, keine Messung von Speicher, Median oder p95. Die drei HUD-Positionen rechts sind für Fähigkeiten vorgesehen. Spielbar bleiben die zwei bestehenden Fähigkeiten.
