# Balancing und statistische Auswertung

## Hafenrunde 0.10.0

[Neue Regeln, Strategiesimulation und offene Abnahmekriterien](MILESTONE_010.md). Die folgenden Werte zu Münzaufträgen nach dem Kai gelten für alte Runs.

## Hafenrunde 0.9.0

content/economy.json setzt acht Schläge, maximal zwölf, eine Startmünze und je einen Schlag pro normalem Loch. Hafengrün zahlt eine Münze. Der Zonenstopp bringt zwei Münzen oder einen Schlag. Hafenmeister verlangt mindestens eine Bande im erfolgreichen Schlag. Ein Kauf kostet zwei Münzen, der einmalige Reserveschlag eine. Zuerst Ausrüstung aufwerten, dann passive Faktoren anwenden. Bandenerhalt ist auf 0,99 begrenzt.

tests/bench.gd spielt Seed 17 mit beiden Ausrüstungen und beiden Routen in je sieben Schlägen. Die 120 Läufe in rounds.gd nutzen eine direkte Eröffnung und schaffen sechs. Damit liegt die optimierte Linie unter dem Richtwert von sieben bis zwölf. Vor einer Verschärfung sind menschliche Versuche nötig. In tests/builds.gd locht der Abprall-Ball in Werft-Variante 0 bei +41° und 95 % Startgeschwindigkeit nach vier Kontakten ein, in Variante 1 bei −27° und 94 % nach drei. Mit dem Handschuh verfehlen beide Linien das Ziel. Prozentwerte sind Simulationswerte nach der Kraftkurve.

## Womit wir anfangen

Der erste Versuchsaufbau ist eine einzelne Gabelung. In der ersten Runde Ziel und vorhergesagte Linie notieren. Die nächste Runde wiederholt den Abschlag mit anderer Ausstattung. Erst nach beiden Versuchen nach dem bevorzugten Weg und dem Grund fragen. Bei der nächsten Person die Startreihenfolge tauschen. Die persönlichen Rückmeldungen werden als solche gekennzeichnet; eine kleine Stichprobe liefert konkrete Verständlichkeitsprobleme, keine belastbare allgemeine Siegquote.

| Hypothese | Vergleich | Beobachtung und mögliche Entscheidung |
|---|---|---|
| Die Ausrüstung beeinflusst die Linienwahl. | Gleiches Angebot, Geometrie und Seed. Je ein Durchgang mit Normalball, Abprall und Bremse. | Ziel, Winkel, Kraft, Bremszeit und Ausgang erfassen. Bei ständig gleichem Ziel zuerst die Geometrie überarbeiten. |
| Ein Auftrag ändert die Risikobereitschaft. | Auftrag mit fester Münzprämie sichtbar versus derselbe Grundriss ohne Auftrag. | Gewählter Weg, Prämienerwartung und nötige Nachschläge. Fehlende Wahländerung anhand Spielerkommentar von bloßer Unklarheit unterscheiden. |
| Ein Beinahetreffer erzeugt eine Entscheidung. | Gleiche Auffangfläche, aus der beide Wege erreichbar sind. Guthaben und Schlagvorrat separat variieren. | Nach dem Fehlschlag erst die neue Absicht abfragen. Versteht der Spieler den Umweg? Wechselt er bei anderem Guthaben begründet das Ziel? |
| Der Boss ist für beide Startprofile lesbar. | Abprall über Bande oder Konterkugel gegen eine Platte; gleicher Anfangszustand. | Anzahl Versuche bis zum ersten erklärten Treffer und Gründe für Fehlschläge. Eine erzwungene Schadensart ist ein Entwurfsproblem. |
| Progression vertieft die Wahl. | Basisausrüstung und freigeschaltetes Bag auf identischen Seeds. | Siegquoten getrennt nach Vorerfahrung; problematisch sind Starts, die eine Route nur per Pflichtfreischaltung erreichbar machen. |

## Zahlen und Auszahlungslogik

Historischer Mini-Run als Prüffall: fünf Schläge, zwei Einstiegs- und zwei Gabelungsschläge, ein erfolgreicher finaler Bossschlag. Diese Rechnung prüft die Regelreihenfolge. Sie ist kein Versprechen für die Gewinnchance. Der Richtwert für die Testzone beträgt ein zurückgewonnener Schlag. Neue Werte tragen Versionsnummer und Einheit. Abprallkoeffizienten, Reibung, Bremsfaktor, Zonenradius und Startvorrat jeweils separat variieren. Seed, Weltkoordinaten und quantisierte Kommandos mit der Engineversion festhalten.

Erwartete Nettokosten einer Route werden aus tatsächlichen Versuchen als durchschnittliche verbrauchte Schläge minus einmalig verdiente Schläge berechnet. Angebote und angenommene Aufträge getrennt zählen. Shops nach Kaufkraft beim Eintritt auswerten; viele leere Geldbeutel können auf Routenverteilung oder schlechte Aufträge hinweisen. Für Reserve null und für wiederholte Kollisionen eigene Regressionen vorsehen. Dauerhafte Aufwertungen dürfen über Ab- und Anbau keinen Mehrfachbonus auslösen.

## Simulation und tatsächliches Spielen

- **Regelprüfungen.** Ein fixer Zustand plus zeitgestempelte Kommandos prüft eindeutige Endbedingungen, Ressourcen und einmalige Effekte. Seed-Batch nur mit dokumentierten Toleranzen. Plattformübergreifende Fließkommaphysik vor jeder Behauptung von Gleichheit vergleichen.
- **Bot-Strategien.** Sichere Linie, Auftragspriorität und Shoppriorität mit identischen Seeds gegeneinander antreten lassen. Erst 30 feste Seeds für Regression, später 1.000 zufällige plus gesondert gespeicherte Problemseeds. Angebote, Ablehnungen, Zielwechsel, Käufe, Rückgaben und Scheitern zählen. Keine dieser Zahlen ist ein bereits gemessener Wert.
- **Spieltests.** Beim Slice als Pilot fünf einzelne Erstspieler-Sitzungen anstreben. Wiederholte Missverständnisse jeweils mit Video oder genauer Eingabefolge belegen. Größere Stichproben vor Entscheidungen über Schwierigkeit. Bei Quoten Zähler und Nenner sowie ein Wilson-Intervall (95 %) angeben. Gepaarte Varianten pro Spieler/Seed getrennt betrachten; zehn Runs derselben Person sind keine zehn unabhängigen Personen.
- **Entwicklungsdaten.** Zuerst lokal, mit explizit ausgelöstem Export im Testbuild. Weder personenbezogene Telemetrie noch Netzwerkdienst für die erste Version nötig. Datensatz enthält Build, Contentversion, Seed, Strategie/Eingabe, angebotene Optionen, angenommene Option, Ergebnis und Testbedingungen. Ein öffentlicher Build verwendet keine Entwickler-Cheats.
- **Beispiel für eine Untersuchung.** Liegt eine Shoproute bei 75 % der beobachteten Wahlen, zunächst die Anzahl der Angebote, die Verteilung der Guthaben und die Ausgangslage prüfen. Erst ein wiederholter Befund bei vergleichbaren Alternativen rechtfertigt eine Preis- oder Geometrieänderung. Diese Schwelle löst eine Untersuchung aus.

Mega Crit beschreibt den gemeinsamen Einsatz von Spieltests, Rückmeldungen und Messdaten beim Balancing. Der Ansatz motiviert die getrennte Erfassung von angebotenen und ausgewählten Optionen. [GDC-Vortrag](https://www.gdcvault.com/play/1025731)
