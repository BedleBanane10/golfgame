# Codex-Aufträge · Tee & Tide

## Teststand B81 · Physikstabilisierung

[Messwerte und vier Geräteprüfungen](BUILD81.md) für beide Seeds. Bei Abweichungen Schlag, Kraft, Blickrichtung und Ebene festhalten. Die Hilfen im Pausenmenü bleiben verfügbar.

## Teststand B80 · Ballphysik

[Vier Geräteprüfungen](BUILD80.md) auf 7029 und 7061. Auf beiden Fundwegen ersten Bodenkontakt und Vorschau vergleichen. Unter dem Steg die Sicht bei Kameradrehung prüfen.

## Teststand B79 · P2a

[Vertrag, Wege und Abnahme](BUILD79.md) · Zwei Auflagen am selben Ort, Wedge-Landung, Abrollen und Rückweg mit dem Putter. Vor der Flutprobe die Sicht unter den Bohlen und das Einlochen auf Geräten prüfen.

## Teststand B78

[Wege und Abnahmekriterien](BUILD78.md) · Auf 7029 und 7061 beide Seiten der Felswand spielen, die Muschel holen und zum Leuchtturm zurückkehren. Sichtkontakt zur Krabbe und zum eintauchenden Ball bei freier Drehung prüfen.

## Teststand B77

[Umgesetzt und offen](BUILD77.md) · Zwei Wege führen zur gleichen Landzunge. Prüfen, ob Spieler den Fundabstecher erkennen und mit Rest-Ausdauer zurückkommen. Freie Regionenwechsel und Gezeiten bleiben offen. Die folgenden Aufträge beschreiben die weitere Planung.

Jeweils einen Abschnitt zusammen mit dem gemeinsamen Rahmen verwenden. Reihenfolge und persönliche Abnahmen siehe [Roadmap](ROADMAP.md).

## Gemeinsamer Rahmen

Vor Start Releases, Branches, PRs, project.godot, AGENTS.md, Token Efficiency und betroffene Dokumentation prüfen. Von der bestätigten Entwicklungsbasis abzweigen, eigener Branch pro Auftrag. Godot 4.7.2 prüfen. Keine technische Umbenennung. Normalmodus, historische Regeln, Replays, Spielstände und getrennte Profile schützen. Nur ein sichtbarer Testmodus. README im Branch ändern, Diff prüfen, CHANGELOG und docs/ROADMAP aktuell halten. Gezielte Tests, vor Auslieferung vollständige Regression inklusive tests/coast.gd und tests/tide.gd. Befehle, Ergebnisse, Grenzen, Framezeiten und Speicherauswirkungen im PR nennen. Bei spielbarem Auftrag Nummer vorab abgleichen, unsignierte ARM64-LiveContainer-IPA Hafengruen-BN.ipa und SHA256SUMS.txt als GitHub-Vorabversion „Hafengrün · Build N · Test · Kurzthema“ veröffentlichen und Links prüfen. Latest nur nach persönlicher Freigabe. Keine anderen Exporte.

## 01 · P0 Referenz sichern – jetzt

Vergleiche B70-Tag mit build70. Reproduziere 7029 und 7061 jeweils frisch mit Wedge, Vector2(1,-0.12).normalized(), Kraft 0,93. Speichere Eingabefolge, Auflösung, Vergleichsbilder und Tickprotokoll für Position, Höhe, Kontakte, Funde, Zonen und Ereignisse. Prüfe Putter, Driver, Bremse und Schub als Gegenprobe. Versuche Hindernisüberlappung, scheinbares Überrollen und früh endende Zielhilfe gezielt an Kanten. Vergleiche Kollisionsform, Ballradius, Vorschau und Bild. Klassifiziere pro Fall reproduziert, offen oder nicht reproduzierbar. Keine stillen Physikänderungen.

Protokolliere Altstand vor/nach Test, Audio, Projektionsabweichung und verfügbare Messwerte. Desktop und Gerät trennen. Für iPhone 16 quer mit Touch und iPad Pro 11 M1 mit Controller Median, p95, Spitzen bei Kontakt und später Flut sowie Speicher vorher/nachher vorsehen. Fehlende Messungen offen lassen. Liefere QA-Protokoll und reproduzierbaren Test, kein Export. Felix’ B70-Eindruck vor neuem spielbaren Test auswerten.

## 02 · P1a Kamera isolieren – nach 01 und Gerätefeedback

Ab B72 ersetzt Variante C die feste Kamera. Vergleiche die perspektivische Ansicht mit B71. Gelände ohne Scherung, gemeinsame Weltpunkte und inverse Eingabe über Camera3D. Neigung und Entfernung an Flug, Rollen und Gefahren anpassen. Drehung beim Zielen sperren und nur bei anhaltender Bewegung nachführen. Ruhige Option erhalten. Keine Änderungen an Simulation oder Spielregeln.

Erweitere tests/coast.gd um bewegte Projektion, Randpunkte, Zoomwechsel und Touch-Rückprojektion bei 640×360, 780×360 und 640×480. Bestehende Toleranz <1,5 px halten. Gleiche Eingabekommandos wie 01 müssen tickgleich bleiben. Controllerziel gegen Touch prüfen. Vorher/Nachher und Messprotokoll liefern. Felix prüft Kante, Putt/Flug, Krabbenabpraller, Orientierung an beiden Ausgängen und HUD/Profilrückkehr.

## 03 · Parallelprobe Gestaltung und Klang – ab 01

Getrennt von 02 eine kurze Uferstrecke auf vorhandener Geometrie vorbereiten. Vor Kameravergleich nur Materialprobe, Schlüsselposen, HUD in Zielgröße und Hörvergleich liefern, kein Export. Nach 02 im selben Testzugang integrieren und gegen identische Kamerafahrt prüfen. [Referenzen](https://github.com/BedleBanane10/golfgame/blob/61e114a3065bb4d990beef77f3c7d80e7ebd4feb/docs/art-direction/v2/Referenzen.md) außerhalb des Spiels belassen.

Matte 3D-Küste, Grasgruppen, Sand, variierte Felsen, Steg, transparentes Wasser, Pegel und warmes Licht. Bewegung von Schaum, Gras und Fahne nur nach echten Zuständen. Räumlicher Ball, Schläger und Loch, Pixel-Krabbe mit Fußpunkt, Schatten, Winde und weltlinker V-Kerbe. Kein globaler Pixelfilter oder Dekokollider. Warnzeit und Radius aus Simulation. Prüfe Trefferursache im Ereignis. Bei fehlendem Beleg neutral bleiben, separaten kompatiblen Ereignistest vorschlagen. Panzer klonkt, Stern und Ping nur bei bestätigter Schwachstelle. Einen Fund einmal darstellen, nie erneut verbuchen.

Ausdauer warm und Energie cyan mit Blitz permanent numerisch und kontinuierlich, 8/12 gleich lang wie 4/6. Kosten, Kraft, Schläger, kurze Linie und offener Ring nur am sicheren Erstkontakt. Bremse und Schub unterscheidbar. Safe Areas prüfen. Schlag ohne Verzögerung, weiße Spur, Eskalation nur bei bestätigten Ketten. Zahlen und Fundtöne bündeln. Drei WAV-Proben gegen Bestand vergleichen, Warnungen freihalten. Bestand bis Hörabnahme erhalten. Musik, Atmosphäre, Spiel und UI getrennt planen. Keine Titelmusik im Expeditionsloop.

## 04 · P1b Verzweigte Küste – nach Kameraabnahme

Verbinde wenige vorhandene Formen zu einer zusammenhängenden Testfläche mit kurzer enger Route, offenem Abschlag und Wiederanschluss. Keine Ladeblende zwischen Modulen. Dokumentiere Ursprung, Grundfläche, Drehungen, Anschlüsse, Höhenprofil, Kollisionsquelle und stabile IDs unabhängig von Arrayreihenfolge. Prüfe feste Seeds, Nahtkollisionen, Zielhilfe, Rückweg und doppelte Funde. Leuchtturm als Orientierung, natürliche Deckung ohne Fernaufklärung. Erst nach persönlicher Wegwahlprobe Dichte mit Platzhaltern messen. Keine neue Region.

## 05 · P2a Ebenen – nach 04

Definiere zuerst den Boden- und Kollisionsvertrag für Rampe, Steg und Unterführung. Isoliere neue Regeln vom alten Regelsatz. Prüfe dieselbe Grundposition oben, unten und im Flug, Rampenkante in beiden Richtungen, Schatten, Vorschau, Landung und Replay. Nur den störenden Vordergrund lokal ausblenden. Alte Seeds müssen unverändert laufen. Erst nach erfolgreichem Test Modelle ergänzen.

## 06 · P2b Flut – nach 05

Öffne die Sandbank bei Ebbe, erhalte bei Flut einen erhöhten Umweg. Eine Strömung als Hilfe und Risiko. Kein globaler Timer. Sicheren Zustand beim Wegwechsel mit Game Design definieren. Für jede unterstützte Anordnung und Tide Hauptausgang mit Grundausrüstung per echten Schlägen im Ausdauerbudget nachweisen, auch bei optionaler Gefahr. Fehlerhaften Seed protokollieren und deterministisch reparieren oder sichere Ersatzanordnung verwenden. Pegel, Schaum und sichtbare Wege mit Simulation abgleichen.

## 07 · P3 Rückreise – vor Wirtschaft

Nach stabilem ID-Vertrag im Testprofil freie Startwahl unter Freischaltungen und Hin-/Rückreise mit temporärem Build prüfen. Schrottküste als Gegenprobe. Gegnerzustand, entnommener Fund, verbrauchte Auffüllung, geändertes Hindernis und Entdeckung nach Reise, Speichern, Laden und erneutem Laden vergleichen. Migration mit alter Beispieldatei prüfen. Wiederholte Rückkehr darf weder Ausdauer noch Belohnung erneut gewähren. Keine Testauszahlung ins Normalprofil. Erst nach erfolgreicher persönlicher Rückreiseprobe Wirtschaft beauftragen.
