# Hafengrün · Build 75 · Test · Kamera und Zielhilfe

Basis build74-camera-input bei 49e15fa. Version 0.35.0 mit Godot 4.7.2. Normalspiel und Latest bleiben B69. Der einzige Testmodus verwendet aim75-profile.v1 und graphics75.v4. Frühere Dateien bleiben bestehen.

## Vier Prüfungen für die Geräteabnahme

1. Seitlich und rückwärts zielen. Kamera im HUD oder R3 drücken. Die Sicht soll einmalig einschwenken und bei kleinen Korrekturen stehen bleiben. Mit ruhiger Kamera langsamer prüfen. Kraft auf 0 zurückziehen, dann bis 100 % erhöhen. 0 bleibt gesperrt.
2. Auf Gras, Holz und Sand die Kontur und Spitze vergleichen. Die Linie ist drei logische Pixel breit mit fünf Pixeln Außenbreite. Wedge bei 93 % in Richtung (1, −0,12) testen. Die Vorschau endet bei der Landung. Hinter der Steinwand verdeckte Teile bleiben ausgespart.
3. Direkt vor der Wand und im flachen Winkel putten. Gold markiert die Ballmitte im Kontakttick. Bei geringer Distanz zeigt ein zusätzlicher Pfeil aus dem Ball heraus. Die blassere Fortsetzung endet spätestens beim zweiten Kontakt. Bei der Krabbe gelten der gestrichelte Ring und die schwächere Fortsetzung für sofortiges Spielen. Warten oder Fähigkeiten können den Verlauf ändern.
4. In Pause beide Hilfen einzeln und zusammen schalten. Im Testlauf bleiben die normalen Ressourcen beim jeweiligen Verbrauch erhalten. Nach erstmaliger Aktivierung gilt die Speichersperre auch nach Abschalten bis zum Verlassen. Über das Menü den letzten regulären Ruhepunkt laden. Keine Auszahlung oder Übernahme in Replays.

## Befund und Nachweis

Die Wand ist zwei Einheiten breit. Der Kapseltest nutzt zusammen mit dem Ball Radius 2. Die Mindestgröße der Kugel im Bild konnte bei weitem Blick einen Weltradius über 1 ergeben. B75 begrenzt ihn auf 1. Die Abdeckung endete 0,04 über der Kollisionshöhe und schließt jetzt bündig ab. Der Ausschnitt im Vordergrund folgt dem projizierten Ball einschließlich Flughöhe. Sand und Gefälle haben eine ebene Grundfläche, das Gefälle wirkt als seitliche Beschleunigung. Die Krabbe bleibt eine perspektivisch skalierte Pixelgrafik mit Kreisradius 3 im Spiel. Die Trefferanzeige setzt an der Kontaktseite an. Die Vorschau liest Wand-, Rand- und Krabbenreaktionen aus derselben Tickfunktion wie der Schlag.

Die Vermutung ist, dass die begrenzte Kugel und die bündige Abdeckung das gemeldete Überlappen verringern. Die genaue Geräteansicht ist offen. Für die Abnahme an derselben Stelle vor und nach R3 auf Überdeckung, lesbare Kontaktmarke und ruhige Sicht achten.

- 38 Godot-Suiten einschließlich tests/coast.gd, Import und Start, 23 Python-Tests, Inhaltsprüfung, Replay bei 30/60/120 FPS, Touch und qa/chain_runs.gd mit 20 random.
- Für beide Versionen TRACE=/tmp/build.bin godot --headless --script qa/camera_ticks.gd mit getrennten Ausgabepfaden ausführen. 180 Schläge für 7029 und 7061, drei Schläger, fünf Richtungen und sechs Kraftwerte. Die 3 236 524 Bytes der erfassten Tickdaten stimmen überein. SHA-256 619ab1deda3296f59e94d024aa2e2ddd4949e02ae96348de8c77c6dd591acf8e.
- Layoutprüfungen bei 640 × 360, 780 × 360 und 640 × 480. Linux-Renderstichprobe mit Mesa bei 640 × 360. Die längere Vorschau und die Sichtprüfung pro Punkt kosten zusätzliche Arbeit. iPhone, iPad, Controller, Median und p95 auf Hardware bleiben offen.
- LiveContainer-Paket mit GOLF_PACK_ONLY=1 python3 ci/livecontainer.py --build 75 und geprüfter ARM64-Laufzeit aus Build 42. Nur IPA und SHA256SUMS.txt.
