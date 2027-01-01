# Hafengrün · Build 79 · Test · Vertikale Erkundung

Godot 4.7.2 · 0.39.0 · build79-vertical ab build78-coast (e03ca51). Die Expedition bleibt auf B69. Nur der Testmodus verwendet bay.vertical79, aim79-profile.v1 und graphics79.v4. Kein Import alter Testdaten. Der Replay-Lader unterscheidet die Karten von B77, B78 und B79.

## Vier Geräteprüfungen

1. **Steg.** Die warme Holzfläche verbindet die beiden grünen Rampen. Von (26, 23) nach Osten mit 55 % putten oder mit dem Wedge bei 34 % auf den Bohlen landen. Von der Mitte nach Süden mit 60 % herunterrollen. Beim Drehen und Zoomen Ball, Schatten und Linienende prüfen. Im Gras am Abschlag darf kein türkisfarbener Ausschnitt entstehen.
2. **Bernstein.** Von Süden bei x = 32 unter den Steg putten. Die Bohlen über dem Ball dürfen nur seine Kontur freigeben. Oben bleibt der Bernstein liegen. Die Krabbe patrouilliert weiter westlich, damit ihr Kontaktbereich die Einfahrten freilässt. Zum Hauptloch über den Südweg zurückkehren. Als Vergleich die B78-Muschelroute über (86, 6) spielen.
3. **Wasser.** Vom Abschlag nach Westen schlagen. Beim Eintauchen erscheint „Wasser −1“, sofern noch Ausdauer verfügbar ist. Nach dem Spritzer kehrt der Ball an den Schlagort auf derselben Ebene zurück. Bei null Ausdauer folgt erst dann die Auswertung. Mit unbegrenzter Ausdauer entfällt der Abzug. Ein überflogener Einschnitt und die trockene Mulde kosten nur den Schlag.
4. **Einlochen.** Die Landmarken stehen sieben Einheiten neben dem Loch. Der helle Außenring markiert den unveränderten Abstand 3,5 bei maximal 39 Geschwindigkeitseinheiten. Der dunkle Schacht ist enger. Der Ball rollt zur Mitte, fällt und löst einen tiefer gestimmten Schlagklang aus. Erst nach 66 Simulationsschritten erscheinen Ergebnis und gesicherte Funde. Auf dem Gerät Klang und Übergang bei beiden Ausgängen prüfen.

## Boden und Nachweis

Die Geländehöhe ergibt sich aus den Rampen und dem B78-Relief. Im Rechteck [28, 36) × [21, 25) liegt zusätzlich die Holzoberseite auf Höhe 3. Der Ball speichert die Höhe relativ zum Boden und die Auflage auf dem Steg getrennt. Die Flugbahn folgt der absoluten Höhe. Von oben zählt der absteigende Schnitt mit dem Deck, von unten begrenzt die Unterseite den Aufstieg. Ein seitlicher Abgang behält zunächst die Höhe und geht in freien Fall über.

[vertical79.gd](../tests/vertical79.gd) vergleicht die Vorschau Schritt für Schritt mit ausgeführten Kommandos bis zum Vorschauende. Beide Fundwege verwenden je acht Putts auf 7029 und 7061, mit mindestens zwei verbleibenden Ausdauerpunkten. Die Startpunkte für isolierte Kantenfälle sind Testkoordinaten. Sie erfordern im Spiel einen Anlauf.

Gegenüber B78 soll die Farbe der Bohlen die obere Route und der Bernstein die untere Route ohne zusätzliche Karte erkennbar machen. Abnahme, wenn beide Wege bei freier Drehung lesbar bleiben und der angezeigte Kontakt mit der Bewegung übereinstimmt. Zusätzliche Geometrie, Höhenabfragen und Shader können Framezeiten beeinflussen. Software-OpenGL dient der Sichtprüfung. iPhone und iPad einschließlich Median und p95 stehen aus.
