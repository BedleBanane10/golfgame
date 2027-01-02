# Hafengrün · Build 80 · Test · Ballphysik

Godot 4.7.2 · 0.40.0 · build80-ballphysik ab build79-vertical (56c7b64). Die Expedition bleibt auf B69. Ein Testmodus mit bay.flight80, aim80-profile.v1 und graphics80.v4. Keine Übernahme früherer Testdaten.

## Vier Geräteprüfungen

1. Von Westen die Rampe zum Steg langsam und schnell anspielen. Beim Anstieg soll der Putter rollen und an der Kuppe je nach Tempo abheben. Oben seitlich abrollen und unten den Bernstein holen. Unter den Bohlen Kamera drehen und zoomen.
2. Driver und Wedge mit gleicher Kraft vergleichen. Auf freier Strecke soll der Driver flacher und weiter fliegen. Ersten Bodenkontakt, Wandabpraller und Wasserstrafe mit der Vorschau vergleichen.
3. Die Krabbe umkreisen und bei Patrouille, Warnung und Treffer beobachten. Scheren und Augen sollen zur Bewegung passen. Die gelbe Platte bleibt an der westlichen Trefferseite. Verdeckung hinter Felsen prüfen.
4. Muschel und Bernstein auf 7029 und 7061 heimbringen. Einen langsamen Ball knapp innerhalb und außerhalb des hellen Kreises spielen. Die Auswertung soll erst nach dem Versinken im runden Schacht erscheinen.

## Technik und Nachweis

B79 führte rollende Bälle auch über konvexe Knicke direkt am Boden. B80 vergleicht die ballistische Höhe aus der bisherigen Steigung mit der nächsten Auflage bei 120 Hz. Der erste Schritt misst die Steigung in Schlagrichtung. Die Flughöhe wird in Weltkoordinaten fortgeschrieben und relativ zum Gelände gespeichert. Die Stegoberseite bleibt eine eigene Auflage. Bei voller Kraft starten Putter, Driver und Wedge mit 0, 8 und 14 Höheneinheiten pro Sekunde. Kosten bleiben 1, 3 und 2.

[flight80.gd](../tests/flight80.gd) prüft beide Wege und Replays, Vorschau bis zum angezeigten Ende, drei Rampen- und Wandgeschwindigkeiten, Deck und Unterführung, Wasser, Blickrichtungen und Schachtgeometrie. Der helle Kreis markiert den Fangradius 3,5. Die Öffnung hat Radius 1,25 und 48 Segmente. Der Übergang dauert weiterhin 66 Ticks.

43 Godot-Suiten, 23 Python-Tests, Inhaltsprüfung, Import, Start, Labor und Schlagreplays bei 30/60/120 FPS sowie Touch-Sequenzen. Zusätzliche Höhenabfragen und Spritevarianten können Laufzeit und Speicher beeinflussen. Bildwirkung, Bediengefühl und Framezeiten auf iPhone und iPad bleiben offen.
