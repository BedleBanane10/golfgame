# Chain Reaction

Hypothese: Auf derselben Bahn lohnt sich je nach Ball ein Umweg über die gelben Banden, ein kontrollierter Stopp oder ein Durchbruch. Verglichen wird mit dem Bremshandschuh aus Build 46. Erfolg bedeutet freiwillige Routenwechsel bei verständlichem Energieverbrauch.

## CR-001 · 0.13.0 · Build 47

Versuchsdock im Hauptmenü. Start 2/6, keine Übernahme. Bremse ×0,27 kostet 1 (zweimal), Schub +42 m/s kostet 2 (dreimal), Kern 144 Ticks kostet 2 (zweimal). Die Bremse verwendet denselben Faktor wie das alte Equipment. Das Spielgefühl muss Felix vergleichen. Nur mit verfügbarem Schub gibt ein Bremsball-Stopp 2 Energie und 150 Ticks Zeit zum Weiterfahren, sonst eine Münze. Sandbox ohne Speicherzugriff auf die Runde.

Run protokolliert Tick und Fähigkeit. Sweep ermittelt den frühesten Kontakt, bei Gleichstand zählt die Reihenfolge der Flächen. Ein gültiger Lochkontakt auf der Strecke bis zum Treffer beendet die Bewegung vor der Reflexion. Dann folgen bei Nichttreffer am Loch Objektwirkung, Belohnung, Restbewegung, Stillstand und Budgetprüfung. Ereignisidentität aus Schlag, Tick und Index. Bezahlte Quellen zusätzlich über Bahn und Objekt gesperrt. Nach 2400 Ticks endet der Schlag. Keine rekursiven Effektaufrufe.

Geprüft unter Linux mit Godot 4.7.2, 23 Headless-Suiten und 19 Python-Tests bestanden. Windows-Export, Xogot und LiveContainer mit geprüftem Build-42-Runtime und gestartetem PCK. Keine Geräteabnahme. Vorschau zeigt den Kontakt vor einer möglichen Zerstörung.

Felix: Dieselbe Linie mit allen drei Bällen spielen. Dann mit allen Fähigkeiten im Ring stoppen und Schub drücken. Wo war der Umweg lohnend? Nächste Aufgabe CR-002, Bumper und Weltreaktionen.

## CR-002 · 0.14.0 · Build 48

Passiv-Auswahl im Versuchsdock. Plus-Bumper lenken radial um. Pfeil oder Stopp im Ring öffnen das Tor. Fassreichweite 18 m, Impuls 44 m/s, Tempo höchstens 175 m/s. Jeder zerstörte Gegenstand wird vor dem Einreihen markiert. Begrenzung über höchstens 16 Objekte, keine rekursiven Aufrufe. Sechs registrierte passive Effekte, einschließlich einer Rückerstattung je Schlag ab 72 m/s.

23 Godot-Suiten, 19 Python-Tests, Replay 30/60/120 und Touch-Sequenzen bestanden. IPA, Windows-ZIP, Xogot-ZIP lokal geprüft. Direkter Release-Upload zu GitHub scheiterte bei Build 47 mit HTTP 401, kein öffentlicher Testdownload bestätigt. Felix: Stoßwelle mit Schrottsammler kombinieren und auf die erste Kiste zielen. Als Nächstes drei Bahnen im Mini-Run.
