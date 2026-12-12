# Build 43 · Präzision

## Richtung

Ein Zug beginnt nach dem bisherigen Tippschutz von vier logischen Punkten. Build 42 behielt bis sieben Punkte die alte Richtung bei. Jetzt wird jeder gültige Zug aus der absoluten Fingerposition relativ zum Startpunkt bestimmt. Nur die lineare Komponente der inversen Canvas-Transformation wirkt auf die Differenz. Anschließend wird die Schrägprojektion der Bahn rückgängig gemacht. Die Richtung wird bei jedem gelieferten Ereignis und beim Loslassen aktualisiert. Keine Glättung, keine Winkelstufen. Der ursprüngliche Slider hat Schrittweite null. Nur die Textanzeige rundet auf zwei Nachkommastellen. Die Physik übernimmt den normalisierten Vektor beim Abschlag und läuft mit 120 Hz.

Bei 100 Querschritten à 0,01 logischen Punkten und fünf Punkten Zug änderte sich der Winkel zuvor 0-mal, jetzt 100-mal. Bei 80 Punkten waren es in beiden Versionen 100 Änderungen. Eine generelle Quantisierung weiter Züge ließ sich damit nicht belegen. Die bisher gestrichelte Linie wechselte je nach Kontakt die Darstellung. Die kurze, durchgehend kantengeglättete Linie verwendet ungerundete Koordinaten. Der Test in tests/milestone_ui.gd führt Touch-Ereignisse in vier Viewportgrößen durch die Oberfläche und prüft die Projektion und den Startvektor. Sensorauflösung und Bildausgabe auf dem Gerät bleiben offen.

## Vorschau

Die freie Rollweite ergibt sich aus Starttempo² geteilt durch den doppelten Rollwiderstand einschließlich Korkkern. Der Ring ist bis 12 m voll sichtbar und blendet per Smoothstep bis 24 m aus. Bei 18 m hat er die halbe Deckkraft. Ein Reichweitenfaktor kann beide Grenzen später gemeinsam skalieren. Die Linie bleibt im Zielzustand unabhängig davon 6 bis 16 m lang. Die Raute zeigt weiterhin Bandenkontakt. Die Vorschau endet am ersten relevanten Kontakt, bei beweglicher Sperre oder Übungshang bleibt sie eingeschränkt. Eine spätere Bremse ist nicht vorhersehbar.

## Einlochen

Lochmitte und Radius (4 m) stammen für Grafik und Physik aus denselben Bahndaten. Der Ballradius (1,7 m) erweitert den Fangbereich nicht. Pro 120-Hz-Schritt sind bei 148 m/s maximal 1,24 m Weg möglich. Das vollständige Überspringen der Mitte war somit keine plausible Erklärung für normale Fehlschläge. Die frühere Prüfung am Schrittende mit 22 m/s Grenze ließ einen Ball je nach Restweg im Loch noch abbremsen. Bei 36 m/s am Eintritt bleiben mittig nach 8 m mit Standardreibung noch rund 24 m/s.

Jetzt zählt der erste Schnitt des tatsächlich zurückgelegten Segments mit der Öffnung. Für eine gerade Durchquerung ist der lotrechte Abstand der Bahn zur Mitte geteilt durch den Radius der relative Versatz u. Die Eintrittsgrenze beträgt 39 × (1 − 0,77 u²) m/s, mit Fangnetz zusätzlich × 1,15. Der Wert 39 lässt den bisherigen schnellen 30-Prozent-Test aus 8 m weiterhin überrollen. Die bestehende Kantenreaktion bleibt auf Streifer beschränkt. Ein abgewiesener Ball wird innerhalb derselben Durchquerung nicht erneut geprüft. Die Schleusensperre bleibt für den gesamten gesperrten Schlag erhalten.

Je Tabellenzelle 288 Fälle aus acht Richtungen, drei Startabständen, drei ersten Teilzeitschritten und vier Kombinationen aus Korkkern und Fangnetz. Angegeben sind Treffer aus Build 42 und Build 43.

| Eintritt m/s | Mittig | 1 m | 3,5 m | 4,1 m |
|---|---|---|---|---|
|14|288 → 288|288 → 288|288 → 288|0 → 0|
|28|288 → 288|288 → 288|0 → 0|0 → 0|
|36|216 → 288|104 → 288|0 → 0|0 → 0|
|42|0 → 144|0 → 144|0 → 0|0 → 0|
|58|0 → 0|0 → 0|0 → 0|0 → 0|

Bei 42 m/s treffen nur Varianten mit Fangnetz. Die Vorschau stimmt bei allen 5.760 Fällen in der Einlochentscheidung überein. Zwei künstlich lange Schritte von 320 ms prüfen zusätzlich das vollständige Überqueren. Ausführen mit `godot --headless --script tests/precision.gd` nach Import.

## Spielstände und Geräteabnahme

Das v3-Format bleibt bestehen. Der Lader spielt alte Befehle `shot` nach alter Regel ab, neue Schläge verwenden `shot2`. tests/recovery.gd lädt tests/fixtures/build42.v3 (Seed 73, Handschuh, mittiger Überroller), locht danach mit neuer Regel ein und lädt die gemischte Historie erneut. Vor einem Downgrade Sicherung behalten, Build 42 kennt neue Befehle nicht.

Auf iPhone und iPad kurze und lange Züge langsam quer bewegen, insbesondere über die ±180°-Grenze. Auf sichtbare Sprünge beim Loslassen achten. Zwischen 12 und 24 m mehrfach hin und her ziehen und beim Abschlag auf das Verschwinden des Rings achten. Mittige und streifende Putts mit und ohne Fangnetz vergleichen. Unter Windows Maus und Controller sowie auf iOS die Wiederaufnahme eines alten Runs prüfen.
