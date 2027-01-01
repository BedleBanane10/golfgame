# Hafengrün · Build 74 · Test · Kamera und Eingabe

Basis ist build73-immersion bei 0a9eda9. Das Normalspiel nutzt weiter B69. Der Testmodus verwendet input74-profile.v1 und graphics74.v4. Frühere Testdateien bleiben erhalten. Fortsetzen lädt den Stand desselben Profils.

## Vergleich mit B73

- Neue Bucht mit Putter, 68 % und Blick entlang der Längsachse starten. Ein Tipp soll die Perspektive unverändert lassen.
- Seitlich und rückwärts ziehen. Die Eingabe behält während des Ziehens die ursprüngliche Projektionsbasis. Bei 54, 55 und 56 % gehen Abstand und Neigung stetig ineinander über. Kurze Putts bis zum Stillstand beobachten.
- Zum Ausgangspunkt zurückziehen oder LT nutzen. Bei 0 % verschwinden die Punkte und der Schlag bleibt gesperrt. RT und Steuerkreuz bis 100 % prüfen. Ein zu teurer Schläger bleibt ausgewählt.
- Bei 7029 und 7061 den Wedge mit 93 % in Richtung (1, −0,12) testen. Die Vorschau endet bei der Landung in Tick 157. Den gestrichelten Ring mit der Krabbenposition im Kontakttick vergleichen.
- Punkte im Abstand von 11 logischen Pixeln und Verdeckung am Steg prüfen. Der letzte Punkt kann bis zu einem Punktabstand vor dem Kontakt liegen. Sehr kurze Wege innerhalb des Ballbilds haben keinen sichtbaren Punkt.

## Nachweis und Grenzen

Godot 4.7.2, Headless. tests/coast.gd prüft unter anderem 780 × 360 und 640 × 480. Die ersten sieben Spalten der Wedge-Aufzeichnung stimmen für beide Seeds in Tick 0 bis 279 mit docs/build73 überein. Für 180 Einzelabschläge wurden die tickweisen Zustandsdaten beider Builds bytegleich verglichen. Zum Wiederholen aus dem B74-Verzeichnis mit einem separaten B73-Checkout in B73 ausführen.

```sh
TRACE=/tmp/b73.bin godot --headless --path "$B73" --script "$PWD/qa/camera_ticks.gd"
TRACE=/tmp/b74.bin godot --headless --script qa/camera_ticks.gd
cmp /tmp/b73.bin /tmp/b74.bin
```

Die Vorschau verwendet die vorhandene Simulation auf einer Kopie. Jeder Tick bis zum Erstkontakt wird projiziert. Die zusätzlichen Kosten sind auf Geräten noch zu messen. Weite Schläge können aus dem Bild führen. Aussehen, Sichtbarkeit neben dem HUD, echte Touch- und Xbox-Bedienung sowie Median und p95 auf iPhone und iPad stehen zur Abnahme aus.
