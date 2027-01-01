# Hafengrün · Build 78 · Test · Küstenlandschaft

Godot 4.7.2 · 0.38.0 · build78-coast ab build77-exploration (e694b3a).
Die Expedition bleibt auf B69. Nur der Testmodus verwendet bay.coast78, aim78-profile.v1 und graphics78.v4. Keine automatische Übernahme. Der Replay-Lader rekonstruiert bay.explore77 weiterhin mit der flachen Karte.

## Vier Prüfungen

1. **Wege.** Vom erhöhten Abschlag nach Norden zur Boje oder südlich um die Felsen zum Leuchtturm spielen. Der Nordweg biegt vor der Boje zum Hauptweg ab. Beim zweiten Einschnitt führt der schmale Landstreifen zur Muschel bei (86, 6). Zurück über (86, 22) zum Hauptausgang. Die Wegpunkte und die Kraftberechnung für echte Putterkommandos stehen in tests/coast78.gd. Bei beiden Seeds bleiben nach dem Abstecher mindestens zwei Ausdauerpunkte.
2. **Verdeckung.** Am Steg hinter die Felswand drehen. Zuerst sollen die Beine, dann Panzer und HP verschwinden. Das Messingziel bleibt an der Westseite. Krabbe, Kontaktschatten, Funde, Schadenszahlen und Partikel liegen im 3D-Raum. Nur um den Ball schneidet der Vordergrundshader ein Sichtfenster aus. Die Kampfregeln bleiben gleich.
3. **Wasser.** Vom Start mit jedem Schläger nach Westen schlagen. Der Ball fällt am Rand bis zur Wasserhöhe −2, spritzt und sinkt für etwa 0,35 s. Danach wird die Abschlagposition ohne weitere Kosten wiederhergestellt. Die Vorschau endet beim Kontakt. Die kurze Klangprobe verwendet die vorhandene Brandung. Der Wedge kann die erste Bucht weiterhin überfliegen.
4. **Zielhilfe.** Zoom, freie Drehung, Rückzentrierung und die Linien A bis C wie in B77 vergleichen. Insbesondere über der Kuppe und bei flachen Blickwinkeln auf die Tiefenwirkung achten.

## Geometrie und Vergleich

Die zwölf Modul-IDs und ihre Planungsrechtecke bleiben erhalten. Bay.water entscheidet anhand derselben 0,5-m-Zellen wie das Geländemesh. Bay.ground beschreibt zwei lineare Höhenprofile mit Kuppen bei x=12 (2 m) und x=72 (1,5 m). Die Neigung beeinflusst das Rollen, im Flug wird der Höhenunterschied verrechnet. Das bisherige seitliche Gefälle im Sand bleibt erhalten. Der Felsdurchgang verwendet den bisherigen Kapseltest mit 2 m Abstand für den Ballmittelpunkt. Die facettierten Steine bilden die Hülle angenähert ab. Grasbüschel, Planken und Sandkörner sind Dekoration. Keine neuen Untergrundregeln.

Bei 7029 und 7061 unterscheiden sich alle 180 Referenzschläge in Endpunkt, Wasserkontakt oder Tickzahl gegenüber B77. Der Start liegt bereits am Hang. Bei 66 Wasserschlägen kommen Fall- und Sinkzeit hinzu. Der Wedge mit 93 % entlang (1, −0,12) landet nach 171 statt 157 Ticks bei (57,26 / 21,33) statt (54,48 / 21,79). Der höhere Start verlängert den Flug. Beide Werte sind in tests/coast.gd abgesichert.

## Reproduktion und Grenzen

Mit Godot 4.7.2 nach dem Import alle tests/*.gd über `godot --headless --fixed-fps 60 --script <Datei>` ausführen. tests/coast78.gd vergleicht die Vorschau tickweise, prüft Kontakt, Rücksetzung, Kosten, Überflug, Replay und acht Routenläufe. tests/explore77.gd hält die historischen 180 Fälle separat fest. Für vier Ansichten `godot --rendering-method gl_compatibility --script qa/coast78.gd` starten. Die PNGs liegen unter user://coast78-0.png bis coast78-3.png.

Lokale Prüfung mit Software-OpenGL. Küstenraster, zusätzliche Dreiecke und transparente Sprites können Aufbauzeit und Framezeiten erhöhen. Die Küste ist in Nahsicht stufig. Der kurze Fall beginnt direkt am ersten Wasserpunkt, ohne horizontale Drift. Licht, Klang, echte Touch- und Controllerbedienung, LiveContainer und Framezeiten auf iPhone und iPad bleiben persönlich zu prüfen.
