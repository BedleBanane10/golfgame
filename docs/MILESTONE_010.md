# Hafenrunde 0.10.0 · Präzision und Routenplanung

## Spielregeln

Ziehe auf der Bahn entgegen der Schlagrichtung. „Fein“ schaltet auf waagerechte Korrekturen um. Vier logische Punkte entsprechen 0,1°. Die Tasten − und + ändern den Winkel um 0,1° und wiederholen beim Halten. Die Stärke bleibt dabei erhalten. Im Controllerbetrieb öffnen Y und X beim Zielen Karte und Ausrüstung. X bremst beim Rollen.

Der Ring zeigt den Stopp ohne Bremse. Eine Raute markiert den ersten Bandenkontakt. Mit Kompass erscheint die Reflexion bis zum nächsten Kontakt oder höchstens 25 m. Der Halbkreis zeigt einen möglichen Lochkontakt. Schraffur kennzeichnet eine unsichere Vorhersage bei geschlossener Schleuse oder im Rampentraining.

Die Karte zeigt den Weg. Das Loch am Kai entscheidet. „Keine“ lässt die direkte Linie zum Shop frei. Flach und steil sperren beide die direkte Linie zum oberen Loch. Die Truhe schließt den Einkauf aus. Ein vorgemerktes Ziel ist eine lokale Anzeige und wird beim Neustart der App verworfen.

Die Reserve kostet eine Münze. Der Auftragsbonus kostet ebenfalls eine Münze, bringt aber erst bei einem erfüllten Zusatzauftrag einen Schlag. Der Bonus lässt sich mit der Reserve kombinieren. Die übrigen Verbesserungen kosten im Shop zwei Münzen. Veränderungen an Bremswirkung, Bandenerhalt und Reibung bleiben dauerhaft. Der Vergleich verwendet dieselbe Startgeschwindigkeit vor und nach dem Kauf. Beim Handschuh wird im Beispiel zu einem festen Zeitpunkt gebremst.

Nach dem Kai bringt der frühere Münzauftrag eine dritte Option beim Fund. Hafenmeister gewährt zusätzlich einen Schlag. Falls drei sinnvolle Angebote unmöglich sind, ersetzt ein Schlag die Auswahlprämie. Der Fund bleibt auf eine Annahme begrenzt und darf abgelehnt werden. Die Schleuse braucht mindestens zwei Schläge. Die Rettung wird nach regulären Prämien verrechnet.

## Kompatibilität

Der Container bleibt Version 3. Regelversion 1 spielt alte Runs mit den bisherigen Preisen, Prämien, Lochkanten und Angeboten zu Ende. Die Datei tests/shop_09.bin stammt aus dem Economy-Test von 0.9.0. Neue Runs verwenden Regelversion 2. Zusätzliche Ereignisse, Bonusauswahl, Abbruchgrund und Eintrittsbudget werden beim Replay geprüft. Die lokale Hilfekonfiguration ist getrennt vom Spielstand.

## Reproduzierbare Prüfung

Mit Godot 4.7.2 im Projektverzeichnis ausführen. Für die Simulation den Editor im Debug-Modus verwenden, da die Prüfszenen Assertions nutzen.

```sh
godot --headless --import
godot --headless --quit-after 5
for suite in tests/*.gd; do godot --headless --fixed-fps 60 --script "$suite"; done
for fps in 30 60 120; do godot --headless --fixed-fps "$fps" --script qa/shots/replay.gd -- "$fps"; done
godot --headless --fixed-fps 60 --script qa/shots/touch.gd
python3 -m unittest discover -s tools/tests
python3 tools/validate_content.py
godot --headless --script qa/balance/strategies.gd -- 1000 /tmp/strategies.csv
godot --headless --script qa/balance/strategies.gd -- 1000 /tmp/direct.csv direct-shop
python3 qa/balance/report.py /tmp/strategies.csv /tmp/direct.csv
```

## Messung vom 12. Dezember 2026

Alle 17 Godot-Suiten, die Touch-Sequenzen, die drei Replay-Bildraten und 15 Python-Tests bestanden. Die neue Matrix umfasst 122 Kombinationen mit bis zu drei Gegenständen inklusive isolierter Fälle außerhalb des regulären Pools. Sie prüft beide Varianten von Werft, Lagune und Schleuse. Die Referenzlinie am Boss spielt die Kugel zurück. Der feste Bandenschlag öffnete die Schleuse in allen 244 Fällen. Die Matrix prüft außerdem vier kurze Rollweiten, drei Bremszeitpunkte und die Auftragsbedingungen einschließlich eines isolierten Hafenmeister-Schlags von der rechten Bande. Insgesamt bestanden 18.038 Prüfungen. Die Matrix weist keine vollständige Abdeckung sämtlicher Winkel, Bremszeitpunkte oder Hafenmeisterlinien nach.

Vier logische Layouts von 640 × 360 bis 1024 × 768 wurden auf überstehende Bedienelemente geprüft. Die rein rechnerische Vorschau mit Kompass benötigte bei einer lokalen Messung über 4.000 Abfragen 0,014 ms im 95. Perzentil. Das ist keine Aussage über Renderzeit oder Touch-Latenz auf iOS.

## Strategiemodell

1.000 Seeds, zwei Ausrüstungen, zwei Routenziele und sieben Strategien. Normalverteilte Eingabefehler betragen 2,5° und vier Prozentpunkte für Anfänger, 0,25° und 0,75 Punkte für Präzision, sonst 1° und zwei Punkte. Der Referenzspieler zielt exakt. Das Modell kennt sichtbare Zielkoordinaten und schätzt die Kraft aus freiem Rollweg. Bei Wiederholungsversuchen streut es die Ziellage. Die Anfängerbremse erfolgt gelegentlich zu einem zufälligen Tick. Das Modell kann weder Lesbarkeit noch menschliches Lernen bewerten.

„Unter 2“ bezieht sich auf Bossankünfte und zählt ausschließlich das Schlagkonto vor der ersten Aktion. Ein bereiter Rettungsring kann einen weiteren Schlag liefern. „Routenziel erreicht“ zählt auch frühe Niederlagen im Nenner. Unterschiede zwischen geplanten und tatsächlich erreichten Routen dürfen wegen der Vorauswahl durch gescheiterte Versuche nicht als kausaler Effekt des Shopbesuchs interpretiert werden.

| profile | Runs | Sieg | Boss erreicht | Median Schläge bei Eintritt | Unter 2 | Routenziel erreicht | Ø Schläge |
|---|---:|---:|---:|---:|---:|---:|---:|
| beginner | 4000 | 37.2% | 71.0% | 3.0 | 12.5% | 80.1% | 10.62 |
| builder | 4000 | 66.5% | 81.0% | 4.0 | 5.0% | 82.5% | 9.67 |
| collector | 4000 | 71.3% | 80.8% | 4.0 | 4.7% | 82.3% | 9.73 |
| defense | 4000 | 98.1% | 99.2% | 7.0 | 0.2% | 99.9% | 9.68 |
| precision | 4000 | 100.0% | 100.0% | 8.0 | 0.0% | 100.0% | 6.28 |
| reference | 4000 | 100.0% | 100.0% | 8.0 | 0.0% | 100.0% | 6 |
| risk | 4000 | 77.3% | 81.0% | 5.0 | 2.0% | 82.6% | 9.05 |

| gear | Runs | Sieg | Boss erreicht | Median Schläge bei Eintritt | Unter 2 | Routenziel erreicht | Ø Schläge |
|---|---:|---:|---:|---:|---:|---:|---:|
| brake_glove | 14000 | 78.3% | 87.9% | 6.0 | 3.2% | 89.9% | 8.74 |
| rebound_ball | 14000 | 78.9% | 87.2% | 6.0 | 2.8% | 89.4% | 8.7 |

| plan | Runs | Sieg | Boss erreicht | Median Schläge bei Eintritt | Unter 2 | Routenziel erreicht | Ø Schläge |
|---|---:|---:|---:|---:|---:|---:|---:|
| chest | 14000 | 85.4% | 97.2% | 5 | 4.1% | 99.6% | 8.76 |
| shop | 14000 | 71.9% | 78.0% | 7 | 1.7% | 79.7% | 8.68 |

| route | Runs | Sieg | Boss erreicht | Median Schläge bei Eintritt | Unter 2 | Routenziel erreicht | Ø Schläge |
|---|---:|---:|---:|---:|---:|---:|---:|
| Kein Ausgang | 2780 | 0.0% | 0.0% | – | – | 0.0% | 9.0 |
| chest | 14068 | 85.7% | 97.6% | 5.0 | 4.1% | 99.1% | 8.77 |
| shop | 11152 | 89.3% | 96.8% | 7.0 | 1.7% | 100.0% | 8.59 |

### Kontrolllauf ohne Zusatzbande bei geplantem Shopbesuch

| Profil | Shop mit wechselnder Bande | Shop ohne Zusatzbande | Sieg ohne Zusatzbande |
|---|---:|---:|---:|
| beginner | 61.5% | 90.8% | 46.3% |
| builder | 65.7% | 99.8% | 90.3% |
| collector | 65.2% | 99.8% | 89.5% |
| risk | 65.5% | 100.0% | 92.0% |

Der Kontrolllauf variiert ausschließlich das Layout auf der Shoproute. Die Hypothese ist, dass der schräge Zugang ohne Vorwissen zu viele Versuche kostet. Die Zusatzbande erklärt einen erheblichen Teil der Differenz. Der Planungshalt benennt deshalb die blockierte Linie vor der Wahl. Die Startwerte bleiben gleich. Die Unterschiede einzelner Strategien liegen im ersten Lauf teils über dem Ziel von 15 Prozentpunkten. Die Beschriftung muss sich im menschlichen Vergleich bewähren.

## Offene Freigabeprüfung

- Mindestens zehn neue Personen ohne Voraberklärung spielen lassen. Jeweils vor der Wahl nach Shop, Truhenkonsequenz, Modifikationsnachteil und Bossphasen fragen. Mindestens neun sollen die einzige Einkaufsmöglichkeit, mindestens acht die übrigen Regeln verstehen.
- Wiederkehrende Spieler mit beiden Versionen in wechselnder Reihenfolge testen. Mittleren absoluten Winkelfehler auf 4, 8, 12 und 24 m messen. Ziel sind mindestens 30 % weniger Fehler. Onboarding separat mit neuen Personen prüfen.
- Kleine und große iPhones, iPad und Windows testen. Safe Areas, Text, Touchflächen, Controllerfokus, reduzierte Bewegung, Abbruch und Wiederaufnahme prüfen. 20 Minuten pro Gerät auf Speicher und Frametimes prüfen. Bei 60 Hz p95 höchstens 16,7 ms anstreben. Vorschau p95 unter 1 ms halten. Eingabe bis zum sichtbaren Frame separat aufnehmen.
- Netto-Routenkosten und Auswahlquoten im nächsten Durchlauf auswerten. Keine Freigabe allein anhand der synthetischen Siegquoten.


## Exportstand

Mit den SHA-256-geprüften Vorlagen von Godot 4.7.2 wurden eine Windows-x64-EXE und ein iOS-Xcode-Projekt erzeugt. Beim iOS-Export meldete Godot die fehlende Einstellung `application/boot_splash/fullsize`. Der Xcode-Projektexport war erfolgreich. Der lokale LiveContainer-Build 42 kombiniert den geprüften ARM64-Player aus Build 35 mit dem neu exportierten Spielpaket 0.10.0. Der Start des Spielpakets und die IPA-Struktur wurden geprüft. LiveContainer auf einem Gerät steht aus. Windows-Start und iOS-Build stehen aus. Das Xogot-Paket (49 KiB) wurde entpackt und headless bis zum Startsignal von Version 0.10.0 geprüft.
