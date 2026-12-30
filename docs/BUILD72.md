# Hafengrün · Build 72 · Test · Perspektivkamera

Felix hat die feste Ansicht von B71 verworfen. Variante C soll im Stillstand mehr Landschaft zeigen und beim Zielen den nächsten Abschnitt lesbar machen. B69 bleibt die freigegebene Expedition. Der einzige Testzugang nutzt perspective72-profile.v1 und graphics72.v4 ohne Übernahme alter Spielstände.

## Vergleich mit build71-camera · 18b9338

Godot 4.7.2 unter Linux, Xvfb, Mesa llvmpipe, OpenGL Compatibility, Audio Dummy, 640 × 360. Der Kampf ist eine gestellte Warnsituation fünf Einheiten westlich der Krabbe nach dem Lauf. Die anderen Bilder zeigen denselben Start und Wedge mit Richtung Vector2(1,-0.12).normalized() und Kraft 0,93. Der Ball überfliegt die Wand und landet bei Tick 157.

| Seed und Phase | B71 | B72 |
|---|---|---|
| 7029 · Stillstand | ![B71 Stillstand](build72/b71/7029-idle.png) | ![B72 Stillstand](build72/b72/7029-idle.png) |
| 7029 · Zielen | ![B71 Zielen](build72/b71/7029-0.png) | ![B72 Zielen](build72/b72/7029-0.png) |
| 7029 · Flug | ![B71 Flug](build72/b71/7029-115.png) | ![B72 Flug](build72/b72/7029-115.png) |
| 7029 · Landung | ![B71 Landung](build72/b71/7029-157.png) | ![B72 Landung](build72/b72/7029-157.png) |
| 7029 · Rollen | ![B71 Rollen](build72/b71/7029-190.png) | ![B72 Rollen](build72/b72/7029-190.png) |
| 7029 · Kampf | ![B71 Kampf](build72/b71/7029-combat.png) | ![B72 Kampf](build72/b72/7029-combat.png) |
| 7061 · Stillstand | ![B71 Stillstand](build72/b71/7061-idle.png) | ![B72 Stillstand](build72/b72/7061-idle.png) |
| 7061 · Zielen | ![B71 Zielen](build72/b71/7061-0.png) | ![B72 Zielen](build72/b72/7061-0.png) |
| 7061 · Flug | ![B71 Flug](build72/b71/7061-115.png) | ![B72 Flug](build72/b72/7061-115.png) |
| 7061 · Landung | ![B71 Landung](build72/b71/7061-157.png) | ![B72 Landung](build72/b72/7061-157.png) |
| 7061 · Rollen | ![B71 Rollen](build72/b71/7061-190.png) | ![B72 Rollen](build72/b72/7061-190.png) |
| 7061 · Kampf | ![B71 Kampf](build72/b71/7061-combat.png) | ![B72 Kampf](build72/b72/7061-combat.png) |

## Messprotokoll

Bestanden unter Linux mit Godot 4.7.2 sind Import, Start, 38 Godot-Tests, 23 Python-Tests, Inhaltsprüfung, Touch-Sequenzen und Schlag-Replays bei 30, 60 und 120 FPS.

Die [B71-Spuren](build72/b71) und [B72-Spuren](build72/b72) stimmen je Seed von Tick 0 bis 279 in den ersten sieben TSV-Spalten überein. Das umfasst Ballposition, Höhe, Wandkontakte, Ereignisse, Zone und Funde. Die beiden letzten Spalten zeigen die unterschiedlichen Bildpositionen. Kamera und Eingabe ändern keine Simulationsregeln.

Im importierten Projekt mit Grafikdisplay und leerem Testprofil wiederholen. Für B71 im selben Aufnahmeablauf die Ballhöhe wie in der alten qa/discovery.gd aus view_scale berechnen.

```sh
mkdir -p /tmp/coast72
TRACE_DIR=/tmp/coast72 godot --audio-driver Dummy --disable-render-loop --fixed-fps 120 --script qa/discovery.gd
godot --headless --fixed-fps 60 --script tests/coast.gd
```

Die Kamera hat 58° vertikales Sichtfeld. Die Neigung zur Horizontalen nähert sich in Ruhe 26°, beim Zielen 51°, beim kurzen Putt 36°, in Bewegung 17–27°, im Flug 43°, bei der Krabbe 53° und nahe der Wand 59°. Die Drehung folgt der gefilterten Geschwindigkeit mit maximal 0,85 rad/s. Die ruhige Option hält die Ausrichtung und nähert sich 40°. Ein lokaler Ausschnitt im Vordergrund schützt den Schatten. Pixelgrafiken bleiben projizierte Overlays, die Messingplatte folgt der weltlinken Trefferzone.

Der Kameratest prüft drei Fenstergrößen, Randlagen, vier Drehungen, Touch, Stick, kurzen Putt, Flug, Landung und einen separaten Wandabpraller. Die gemessene Rückprojektion lag unter 0,001 px. Die Vorschau zeigt nur den sichtbaren Ausschnitt. Entfernte Zielpunkte können außerhalb des Bilds liegen.

## Geräteabnahme

1. Beim Ziehen und Halten des Sticks auf eine stabile Zielrichtung achten.
2. Kurzen Putt mit der ruhigen Kamera vergleichen.
3. Im Wedge-Flug Schatten und Landung verfolgen.
4. Bei einem Wandabpraller die Drehung beurteilen.
5. Messingseite aus verschiedenen Richtungen anspielen und ins Normalprofil zurückkehren.

Die IPA verwendet die geprüfte unsignierte ARM64-Laufzeit aus Build 42 mit neuem Godot-Paket. Geräteabnahme, Frametimes, Speicher und Bediengefühl auf iPhone und iPad stehen aus.
