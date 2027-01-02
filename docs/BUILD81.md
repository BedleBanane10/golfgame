# Hafengrün · Build 81 · Test · Physikstabilisierung

Godot 4.7.2 · 0.41.0 · build81-physikstabilisierung ab build80-ballphysik (edbb605). Die Expedition bleibt auf B69. Der Test verwendet bay.contact81, aim81-profile.v1 und graphics81.v4. Alte Spielstände und Replay-Kennungen behalten ihre Regeln.

## Vier Geräteprüfungen

1. Auf der Westrampe mit dem Putter bergauf und bergab spielen. An der Kuppe auf den Übergang in den Flug achten. Auf ebenem Boden Driver und Wedge bei gleicher Kraft vergleichen.
2. Den Steg längs befahren, seitlich verlassen und von Süden durch die Mitte unter den Bohlen spielen. Der Bernstein gehört zur unteren Ebene. Von oben landen und unter dem Steg einen Wedge versuchen.
3. Bei 1 %, 19 % und 68 % Kraft drehen, neigen und zoomen. Die Richtung soll auch bei sehr kurzem Weg lesbar bleiben. Markierung und tatsächlichen Erstkontakt an der Wand vergleichen.
4. Auf 7029 und 7061 beide Fundwege abschließen. Wasserstrafe, Krabbenstoß, Fähigkeiten, Wiederholung und Einzug in den Schacht prüfen.

## Modell und Grenzen

B80 führte Geschwindigkeit und Höhe beim Wechsel der Auflage getrennt fort. B81 berechnet je Tick die räumliche Geschwindigkeit und die Weltposition des Kugelmittelpunkts aus den vorhandenen Zustandsfeldern. Die Höhe im Spielzustand bleibt der Abstand der Ballunterkante zum Gelände. Radius 0,55 in Weltkoordinaten, unabhängig vom Zoom. Die Geländeauflage folgt dem Höhenfeld unter dem Mittelpunkt. Die gerundete Kugel wird gegen die Stegkörper und den Felsriegel bewegt. Kleine Felsfacetten bleiben optische Details.

Bei 120 Hz wird die Bewegung in Abschnitte von höchstens rund 0,2 Einheiten geteilt. Die Schwerkraft von 20 wirkt im Flug vertikal und beim Rollen tangential zur Auflage. Rollverzögerung 23. Ein Gefälle unter der bisherigen Flugbahn löst den Kontakt. Die erste Geländekreuzung im Flug wird durch Intervallschachtelung bestimmt. Für feste Hindernisse sucht die Simulation entlang des Wegs die erste Berührung mit Flächen, Kanten oder Ecken. Der Tick endet beim Stoß. An Seiten und Decken bleiben 55 % der normalen Geschwindigkeit mit umgekehrtem Vorzeichen erhalten. Bei Landungen bleiben 62 % der tangentialen Geschwindigkeit. Über 9 Einheiten normaler Aufprallgeschwindigkeit federt der Ball mit 22 % zurück. Alle Abstimmungen einschließlich Loft 0/8/14 für Putter/Driver/Wedge sind Testwerte.

Das Ausblenden der Spur in jedem Prozessdurchlauf entfällt. Die Tiefe bleibt aktiv. Anfang und Ende der Linie berücksichtigen die tatsächlich simulierte Länge. Liegt das Ende im projizierten Ball, zeigt ein kurzer Pfeil am Rand die Richtung. Dieser Pfeil gibt keine zusätzliche Reichweite an.

## Nachweis

[Tickprüfung](../tests/contact81.gd) mit [13 Fällen](../qa/cases81.gd) bei 6, 16 und 32 Einheiten/s, im Extremfall jeweils mit Faktor 120. [Renderlauf](../qa/render81.gd) mit denselben Fällen und neun Zielansichten. Ausführen mit Godot 4.7.2 über `godot --headless --script tests/contact81.gd` und `godot --resolution 720x405 --script qa/render81.gd`. PNGs liegen in user://. Stichwerte nach einem Tick, gerundet.

| Fall | Erwartung | Messung |
|---|---|---|
| Ebene | Verzögerung 23/120 | 16 → 15,808 |
| Rampe | Höhenimpuls folgt der Steigung | bei 16 aufwärts +7,04, abwärts −7,10 |
| Kuppe und Stegkante | freier Flug ohne Sprung auf die untere Ebene | bei 16 Abstand 0,049 bzw. 3,000 |
| Wand und Extremtempo | Umkehr vor dem Riegel bei x=44 | auch bei 3840 Kontakt bei x=42,45 |
| Steg oben | sanft aufliegen oder hochfedern | Höhe 3, bei 6 vertikal 0, bei 16 danach +3,53 |
| Unterseite | nach unten reflektieren | Höhe 1,65, bei 16 danach −8,79 |
| Seite und Pfeiler | normale Richtung umkehren | bei 16 danach −8,80 bzw. −8,69 |
| Schrägkontakt | tangentiale Komponente erhalten | (9,60 / 12,80) → (9,60 / −7,04) |
| Wasser | Sinken statt Weiterrollen | in allen drei Fällen horizontale Geschwindigkeit 0 |

Beide Fundwege schließen auf beiden Seeds mit je zwei Restpunkten ab. Die Zielpunkte der Testschläge berücksichtigen die veränderte Reichweite. Zusätzlich laufen die alten B80-Wege unter ihren ursprünglichen Regeln. 44 Godot-Suiten, 23 Python-Tests, Inhaltsprüfung, Import, Start, Labor und Schlagreplays bei 30/60/120 FPS sowie Touch-Sequenzen. Die zusätzlichen Kontaktabfragen kosten Rechenzeit. Software-Rendering auf Linux erlaubt keine Aussage zu Framezeiten oder Bediengefühl auf iPhone und iPad.
