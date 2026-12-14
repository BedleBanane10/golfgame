# Chain Reaction

> **Historischer Stand der Builds 47–49.** Die bisherigen Energiequellen, bedingten Itemeffekte und die Reihenfolge CR-004/005 sind als Vorgabe überholt. Bei Widersprüchen gilt der [Gameplay-Auftrag](GAMEPLAY_REWORK.md). Persönliche Abnahme nach SIM-006 vor weiterer Contentproduktion.

Hypothese: Auf derselben Bahn lohnt sich je nach Ball ein Umweg über die gelben Banden, ein kontrollierter Stopp oder ein Durchbruch. Verglichen wird mit dem Bremshandschuh aus Build 46. Erfolg bedeutet freiwillige Routenwechsel bei verständlichem Energieverbrauch.

## CR-001 · 0.13.0 · Build 47

Versuchsdock im Hauptmenü. Start 2/6, keine Übernahme. Bremse ×0,27 kostet 1 (zweimal), Schub +42 m/s kostet 2 (dreimal), Kern 144 Ticks kostet 2 (zweimal). Die Bremse verwendet denselben Faktor wie das alte Equipment. Das Spielgefühl muss Felix vergleichen. Nur mit verfügbarem Schub gibt ein Bremsball-Stopp 2 Energie und 150 Ticks Zeit zum Weiterfahren, sonst eine Münze. Sandbox ohne Speicherzugriff auf die Runde.

Run protokolliert Tick und Fähigkeit. Sweep ermittelt den frühesten Kontakt, bei Gleichstand zählt die Reihenfolge der Flächen. Ein gültiger Lochkontakt auf der Strecke bis zum Treffer beendet die Bewegung vor der Reflexion. Dann folgen bei Nichttreffer am Loch Objektwirkung, Belohnung, Restbewegung, Stillstand und Budgetprüfung. Ereignisidentität aus Schlag, Tick und Index. Bezahlte Quellen zusätzlich über Bahn und Objekt gesperrt. Nach 2400 Ticks endet der Schlag. Keine rekursiven Effektaufrufe.

Geprüft unter Linux mit Godot 4.7.2, 23 Headless-Suiten und 19 Python-Tests bestanden. Windows-Export, Xogot und LiveContainer mit geprüftem Build-42-Runtime und gestartetem PCK. Keine Geräteabnahme. Vorschau zeigt den Kontakt vor einer möglichen Zerstörung.

Felix: Dieselbe Linie mit allen drei Bällen spielen. Dann mit allen Fähigkeiten im Ring stoppen und Schub drücken. Wo war der Umweg lohnend? Nächste Aufgabe CR-002, Bumper und Weltreaktionen.

## CR-002 · 0.14.0 · Build 48

Passiv-Auswahl im Versuchsdock. Plus-Bumper lenken radial um. Pfeil oder Stopp im Ring öffnen das Tor. Fassreichweite 18 m, Impuls 44 m/s, Tempo höchstens 175 m/s. Jeder zerstörte Gegenstand wird vor dem Einreihen markiert. Begrenzung über höchstens 16 Objekte, keine rekursiven Aufrufe. Sechs registrierte passive Effekte, einschließlich einer Rückerstattung je Schlag ab 72 m/s.

23 Godot-Suiten, 19 Python-Tests, Replay 30/60/120 und Touch-Sequenzen bestanden. IPA, Windows-ZIP, Xogot-ZIP lokal geprüft. Direkter Release-Upload zu GitHub scheiterte bei Build 47 mit HTTP 401, kein öffentlicher Testdownload bestätigt. Felix: Stoßwelle mit Schrottsammler kombinieren und auf die erste Kiste zielen. Als Nächstes drei Bahnen im Mini-Run.
## CR-003 · 0.15.0 · Build 49

Im Hauptmenü **Chain Reaction · Experiment** wählen. Die drei Startknöpfe beginnen jeweils einen neuen Mini-Run. Nur dieser Spielstand wird dabei ersetzt. Die **Sandbox** bietet alle drei Bahnen und das Versuchsdock ohne Speichern an. In der Sandbox ist pro Ball die Startfähigkeit oder der gesamte Satz verfügbar. Im Run kommen einzelne Fähigkeiten als Fund hinzu. Nach Flipperdock und Schleuse gibt es jeweils einen freien Fund und einen optionalen Einkauf für zwei Münzen. Ein Ballwechsel erhält vorhandene Fähigkeiten. Acht Schläge, Sieg auch mit dem letzten Schlag.

Getestet unter Linux, Godot 4.7.2. 25 GDScript-Suiten einschließlich neun Bahn-Ball-Paarungen, Replay des Mini-Runs, Grenzfälle für Budget, Stoppfenster und Wasser sowie Maus, Touch und Pad im Fenster. 20 Python-Tests bestanden, Inhaltsprüfung erfolgreich. Replays mit 30/60/120 FPS ohne Abweichung und Touch-Sequenzen bestanden. Frisch entpacktes Xogot-Projekt und IPA-PCK starten mit Build 49. Unsignierte ARM64-IPA aus der geprüften Laufzeit 42, Windows x64 exportiert und ZIP geprüft. Die Sandbox des Entwicklungsrechners blockierte die Editor-Listener beim Import. Der erneute Import außerhalb dieser Beschränkung verlief ohne Fehlermeldung. Kein Start der Windows-EXE auf einem Windows-Gerät, kein iOS- oder Xogot-Gerätetest, keine Aussage zu Geräte-FPS.

### Simulation

Reproduktion mit `godot --headless --script qa/chain_runs.gd -- 1000`. Seeds 0 bis 999 pro Ball, ±0,042 rad und ±6 % Tempo um vorberechnete Zielschläge. Jeder fünfte Seed zielt am Dock zunächst auf die obere Bande. An der Schleuse zielt der Agent auf den Ring. Der Bremsball wählt Schub als ersten Fund, bremst bei Tick 61 und startet im Ring erneut. Der Abprallball nutzt Schub bei langen Wegen direkt am Start. Im Lager nutzt der Abrissball den Kern. Die anderen versuchen in jedem vierten Seed das Fass und sonst den oberen Weg. Sonst letzter Fund, Einkauf übersprungen. Keine Optimierung des Shops. Erfasst werden tatsächlich gutgeschriebene Energie ohne Startguthaben und Münzen einschließlich Lochbonus. Umwege sind näherungsweise Schläge mit Energiebanden-, Schalter-, Bumper- oder Explosionsereignis. Ketten zählen Schläge mit mehreren Zerstörungen.

| Startball | Siege | Ø Schläge | Ø Energie + / − | Einsätze gesamt | Ø Münzen | Umwege | Ketten | ungültig |
|---|---:|---:|---:|---|---:|---:|---:|---:|
| Abprall | 984 | 6,59 | 0,21 / 3,84 | 1918 Schub | 6,40 | 1463 | 250 | 0 |
| Brems | 995 | 6,26 | 2,00 / 3,00 | 1000 Bremse, 1000 Schub | 4,98 | 1465 | 250 | 0 |
| Abriss | 997 | 6,36 | 6,00 / 2,00 | 1000 Kern | 9,33 | 2158 | 1000 | 0 |

Die drei Läufe dauerten 20,67 / 20,73 / 19,33 Sekunden für 1.051.289 / 1.047.687 / 1.012.864 Ticks inklusive Agent und Auswertung. Die Differenz von 1,3 Prozentpunkten ist wegen der hohen Trefferquote wenig aussagekräftig. Die Agenten kennen alle Wege. Vor allem der Abprallagent nutzt kaum Banden. Die späten Münzen im Lager können bislang nicht mehr ausgegeben werden. Offene Frage für den Playtest ist, ob frühere Abrisschancen und eine attraktivere Bandenroute sinnvoll sind. Spielzeit 5–10 Minuten ist ein Ziel, keine Messung.

### Release-Stand

Builds 47, 48 und 49 liegen als lokale Pakete mit SHA256SUMS.txt vor. [Build 49](https://github.com/BedleBanane10/golfgame/releases/tag/v0.15.0-cr.49) wurde im [Lauf 49231474518](https://github.com/BedleBanane10/golfgame/actions/runs/49231474518) neu gebaut und als Pre-Release veröffentlicht. Alle drei Downloads wurden mit den veröffentlichten Prüfsummen verifiziert. Für den Download gelten die Prüfsummen des GitHub-Builds. 47 und 48 bleiben lokal. Build 46 bleibt stabil und seine drei heruntergeladenen Pakete stimmen mit den veröffentlichten Prüfsummen überein. Die numerischen App-Versionen berücksichtigen die Vorgaben von ci/godot.py. Keine Änderung am Archivierungsworkflow. Das Ereignislimit wird strukturell über sechs Sweeps pro Tick, maximal 16 Weltobjekte, Einmalmarkierungen und eine iterative Warteschlange umgesetzt. Es gibt keinen pauschalen Abbruch nach 64 Meldungen, der berechtigte Prämien verlieren könnte.

## CR-004 · Felix

1. Spiele im Versuchsdock jeden Ball einmal mit der Startfähigkeit. Versuche den direkten Weg und dann einen freiwilligen Umweg. Was hat dich zum Umweg bewogen?
2. Wähle alle Fähigkeiten. Vergleiche die Bremse mit Build 46. Stoppe im Ring und gib Schub. Wann war klar, was Energie kostet und woher neue Energie kommt?
3. Kombiniere Kollisionsgenerator und Impulsverstärker im Flipperdock. Probiere Schalter und Stopp in der Schleuse. Vergleiche im Lager den oberen Weg mit Schrottsammler und Stoßwellenkern am Fass. Welche Kombination hat deine Planung geändert?
4. Spiele drei Mini-Runs mit wechselndem Startball. Notiere pro Run Gerät, Dauer, Restschläge, Fehlbedienungen und unklare Effekte. Bewerte Spaß und Steuerbarkeit je Fähigkeit von 1 bis 5.
5. Wähle frei für einen vierten Versuch. Welchen Ball nimmst du und warum? Welche Funde würdest du auslassen? Gibt es eine konkrete Situation, in der du nach dem Schlag nur zugesehen hast?

Nächste Aufgabe: Felix' Rückmeldung zu Spielspaß, Routenwahl, Bedienung und Abnahme auswerten. CR-005 bleibt bis zur positiven Freigabe gesperrt.
