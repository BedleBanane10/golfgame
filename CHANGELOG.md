# Änderungen

## 0.5.0 · Planungshalt

Nach dem Einlochen die Kai-Bande in der Vorschau einstellen und mit „Zum Kai“ festlegen. Die zweite Bahn übernimmt Münzen und Ausrüstung. [Test und Spielstände](docs/releases/0.5.0.md)

## 0.4.0 · Kraftvergleich und Lochkante

Auf dem Grün ziehen, am Rand auch aus der Feldmitte. Zug und Regler dosieren kurze Putts fein und verlängern mittlere und lange Schläge gleichmäßig. Im Auftragsmenü stehen sechs Vergleichsputts mit alter (A) und neuer (B) Kraftkurve sowie eine Übungsrampe bereit. Die Lochkante berücksichtigt Tempo und seitlichen Versatz.

## 0.3.3 · Putt-Dosierung

Die sichtbare Lochöffnung ist um ein Viertel breiter. Die Kraftanzeige stellt freien Rollweg und Entfernung zum Loch gegenüber. Ein Ring zeigt auch bei längeren freien Schlägen den geschätzten Endpunkt innerhalb der Bahn.

## 0.3.2 · Einlochen

Der Ball trägt seine Anrollrichtung über die Kante, sinkt hinter den vorderen Lochrand und wird im Schacht dunkler. Die Schlagwertung erscheint nach dem Fall.

## 0.3.1 · Steuerungstest

* Am Ball entgegen der Schlagrichtung ziehen. Loslassen übernimmt den Entwurf, ein Tipp auf „Abschlagen“ spielt ihn. Erneutes Ziehen korrigiert den Schlag. Die Regler bleiben für Vergleichsversuche zugänglich.
* Die Kraftanzeige schätzt den freien Rollweg auf ebenem Grün. Bei kurzen Schlägen markiert ein Ring den geschätzten Endpunkt. Ein zu schneller Durchlauf am Loch wird angezeigt.
* Der native Prüflauf erzeugt zusätzlich eine Geräte-IPA für den manuellen Gast-App-Test. Zum Spielen in einem bereits eingerichteten LiveContainer die IPA in Dateien speichern und in LiveContainer über Plus auswählen.

## 0.3.0 · Zonenstopp

* Am Tee zwischen freiem Spiel und zwei Aufträgen wählen. Die feste Prämie wird bei Stillstand innerhalb der markierten Fläche einmalig ausgezahlt.
* Ein verdienter Zusatzschlag kann den letzten Schlag retten. Die Ausrüstung bleibt dabei gebunden.
* Bei aktivem Auftrag wird die letzte Ruhelage mit Prämie und Schlagvorrat gesichert. „Neu starten“ beginnt eine frische Bahn. [Testanleitung](docs/releases/0.3.0.md)

## 0.2.0 · Ausrüstung am Abschlag

* Vor dem ersten Schlag zwischen Bremshandschuh und Abprall-Ball wählen. Der Handschuh hat eine Bremsladung pro Bahn. Der goldene Ball behält mehr Tempo an den Banden.
* „Bandenlinie“ stellt einen Vergleichsschlag ein. „Neu starten“ übernimmt Ausrüstung und die Richtung und Kraft des ersten Schlags. Am Tee kann die Ausrüstung erneut gewählt werden.
* Fünf Referenzschläge laufen jeweils bei 30, 60 und 120 simulierten Bildern pro Sekunde. [Testanweisung](docs/releases/0.2.0.md)

## 0.1.0 · Testkandidat

* Erste einzelne Messbahn Hafengrün mit Richtung, Kraft, Banden, einmaligem Bremseinsatz, Loch und Neustart.
* Versionsanzeige und lokale Testmarke für einen späteren Updateversuch.
* Abgetrennter Beispielkatalog und Inhaltsprüfung. Kleines Projektpaket für den Host-Editor auf iPhone/iPad.
* Build 6 wurde im Hauptzweig geprüft. Der exportierte Windows-Player startet. Im iPhone-16-Simulator erhält der aktualisierte Build die Testmarke seines Vorgängers. Der Touch-Test mit Xogot auf dem echten Gerät steht aus. [Abnahmeprotokoll](docs/PROBE_RESULTS.md#github-abnahme--build-6)
