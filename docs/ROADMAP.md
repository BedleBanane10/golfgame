# Von der Prüf-App bis zur Veröffentlichung

## Nächster Meilenstein · Gameplay-Rework

**Vorbereitet, Umsetzung offen.** Der [vollständige Auftrag](GAMEPLAY_REWORK.md) ersetzt widersprüchliche Vorgaben aus [Chain Reaction](MILESTONE_CHAIN_REACTION.md). Die alte Warteposition CR-004 ist überholt. Die persönliche Gameplay-Abnahme folgt auf SIM-006. Ältere Phasen und Mengenziele weiter unten sind Hintergrund für die spätere Planung.

### Startauftrag für den Zielmodus

Arbeite auf `sim/gameplay-rework` ab dem dokumentierten Stand von `experiment/chain-reaction` (Build 49, `d2ec632`). Lies AGENTS.md und docs/GAMEPLAY_REWORK.md. Setze SIM-001 bis SIM-006 in dieser Reihenfolge eigenständig um. Halte je Schritt Commit, Testbefehl, Ergebnis, offene Nachweise und gegebenenfalls Release-Link fest. Beende die Arbeit mit dem geprüften Testrelease zur persönlichen Abnahme. Warte danach auf Feedback.

| Offen | Arbeit und Abschlussnachweis |
|---|---|
| SIM-001 · Energie | Vorher Regressionen in `tests/chain.gd`, `chain_input.gd` und `chain_run.gd` erfassen und alten Spielstand sichern. In `app/chain.gd` Bremsrückgabe, Kontaktserien, Bumper-, Banden-, Präzisions- und Zerstörungsgewinne durch Kugelkontakt ersetzen. Werte aus `content/chain.json`. Für jeden Ball Start 2/6, +1, Grenze, Kosten, Schlagreset und einmalige Aufnahme je Bahn prüfen. |
| SIM-002 · Statistik | Gemeinsame Berechnung und Contentvalidierung. Kombinationen, Grenzen, Rundung und Einfluss von Glück auf zukünftige Angebote mit festen Seeds belegen. |
| SIM-003 · Items | Alle bisherigen IDs gemäß Abschnitt 9 bewerten. Kleinen Pool, Ballmerkmale und Stufen einzeln sowie kombiniert prüfen. |
| SIM-004 · Golfbag | Vier Statistikgruppen und Herkunft anzeigen. Für alle sechs Änderungen Vorschau gegen bestätigtes Ergebnis prüfen. Abbruch lässt Run und Zufallsfolge unverändert. Touch, Maus und Controller prüfen. |
| SIM-005 · Bahnen | In Flipperdock, Schleuse und Schrottlager direkte und alternative Linien mit reproduzierbaren Schlägen vergleichen. Ressourcen, Schlagkosten und Stillstand erfassen. |
| SIM-006 · Abnahme | Migration, Belohnungen, Replays, Eingaben, Lesbarkeit und Frametimes gegen Build 49 prüfen. Vollständige Regressionen und Exporte gemäß AGENTS.md. Reale Geräteversuche getrennt ausweisen. Spielprobe gemäß [GDD](GDD.md) vorlegen. |

Nach jedem abgeschlossenen spielbaren Abschnitt GitHub-Release mit Tag, Latest-Markierung, Release Notes, unsignierter ARM64-LiveContainer-IPA, Windows- und Xogot-ZIP sowie SHA256SUMS.txt bereitstellen. Downloads und Prüfsummen prüfen, stabile Releases erhalten. README und CHANGELOG fortschreiben. Keine kostenpflichtigen Dienste ohne Freigabe.

## Frühere Planung und Ausblick

## 0.12.0 · Persönlicher Spieltest

[Vergleich der drei Startausrüstungen](releases/0.12.0.md) auf den vier bisherigen Bahnen. Die persönliche Freigabe für den nächsten Umfang steht aus.

## 0.11.0 · Fundament der großen Hafenrunde

Die Vier-Bahnen-Runde dient als Referenz für den neuen Effektkatalog. Als Nächstes folgen die erste spielbare Auswahl mit zwölf passiven Gegenständen, drei Starts und vier Fähigkeiten sowie ein persönlicher Linienvergleich. Danach ist eine zusätzliche Acht-Bahnen-Runde mit zwei Shops vorgesehen. Ziel des gesamten Meilensteins sind fünf Starts, 30 passive Teile und acht Fähigkeiten.

## Phase 3 · Entwicklungskandidat 0.9.0

[Die erste Hafenrunde](releases/0.9.0.md) deckt die beiden Wege bis zum gemeinsamen Boss ab. [Nachweise](releases/HAFENRUNDE.md). Vor dem Vertical Slice werden Linienwahl, Lesbarkeit und Spielgefühl auf echten Geräten bewertet. Weitere Biome und Meta-Fortschritt bleiben zurückgestellt.

Die Entwicklung hat zwei getrennte Nachweise. Ein **spielbarer Entwicklungsstand** kann kostenlos im nativen Windows-Player, in einem iOS-Simulator und auf iPhone/iPad im kostenlosen Xogot-Lite-Editor erprobt werden, soweit die jeweilige Ausführung funktioniert. Vor dem Import Prüfpaket, Engineversion und Gerätekompatibilität prüfen. Ein **eigenständig installierbares iOS-Release** verlangt zusätzlich die signierte IPA, Bereitstellung, reale Installation und Update. Die Apple-Developer-Mitgliedschaft ist bis zur inhaltlich fertigen Fassung zurückgestellt. Ein Lauf in Xogot ermöglicht Feedback mit echtem Touch und Display. Er belegt weder die Laufzeit des eigenständigen Players noch die Signierung. [Xogot im australischen App Store](https://apps.apple.com/au/app/xogot-godot-for-ipad-iphone/id6469385251)

| Phase | Konkretes Inkrement | Nachweis für den Abschluss |
|---|---|---|
| 0 · Bestand und Entscheidung | Altstände unverändert sichern, Historie und Prototypen vergleichen, technische Alternativen gewichten. Produktionsentscheidung mit Revisionsgrund und offener Apple-Abnahme ablegen. | Wiederherstellbarkeit des Archivs und Verweise auf tatsächliche Quellen. Annahmen und nicht zugängliche Quellen benannt. Engine im Headless-Versuch ausgeführt. |
| 1 · Kostenlose Prüfkette | Kleinstprojekt mit Version und gespeicherter Testmarke. Standardrunner, Tests, Windows-Player, iOS-Simulator und kleines Xogot-Prüfpaket. | Belege aus CI für den Start der echten Windows-EXE und Simulator-App am selben Commit. Nacheinander zwei Builds mit erhaltener Testmarke prüfen. Erster Geräteversuch in Xogot mit dokumentiertem Ergebnis. Ein kostenpflichtiger Runner oder eine kostenpflichtige Xogot-Funktion ist kein Ausweichweg. |
| 2 · Prototyp | Eine handgebaute Bahn, getrenntes Zielen und Schlagen, Ballkontakt, Stillstand, Ausgänge und Neustart. Dieselbe Lage mit Abprall-Ball und Bremshandschuh. | Referenzschläge reproduzierbar, beide Ausrüstungen beeinflussen die Linienwahl; kein Doppelschlag durch Gestenende. Ein Spieler erklärt nach seinem Versuch, wie er ihn korrigiert. Eingabefehler und Physikfehler getrennt erfassen. |
| 3 · Erster vollständiger Run | Startwahl, freiwilliger Auftrag, Halt, Gabelung, unterschiedliche Belohnungen und derselbe Boss. Speichern an einem stabilen Übergang. | Zwei Wege vom Start bis zum Ende, dieselbe Belohnung nie doppelt. Letzter Schlag mit Sieg, gerettetem Vorrat und Niederlage in separaten Tests. Speichern/Laden setzt Run und gehaltener Vorrat konsistent fort. |
| 4 · Vertical Slice | Ein repräsentatives Biom mit fertiger visueller Sprache, lesbarem UI, eigenem Audio, zwei erkennbaren Spielstilen und fertiger Belohnungsentscheidung. | Durchgehender repräsentativer Abschnitt, zwei Strategien tatsächlich spielbar. Unvorbereitete Spieler verstehen auch Fehlversuche. Produktivitätsprobe: eine neue bestehende Effektkombination über die Daten ergänzen und validieren. |
| 5 · Alpha | Gesamter Run über mehrere Biome, Bossfolge, Freischaltungen und vollständiger Speicherzyklus. Platzhalter bleiben bei Inhalten zulässig. | Anfang und Ende mit frischem Spielstand erreichbar. Das geplante Regelwerk ist integriert. Migration aus einer älteren Save-Version und unterbrochener Start funktionieren. Keine Sackgassen im festgelegten Seed-Korpus. |
| 6 · Content und Balancing | Inhalte in kleinen Familien produzieren. Angebots-, Wahl- und Ergebnisdaten vergleichen. Nur bestätigte Inhalte erhalten finales Audio und Grafik. | Für jeden aufgenommenen Inhalt eine konkrete veränderte Entscheidung mit Beispielseed. Durchsatz und Reviewaufwand eines typischen Contentpakets erfasst. Umfang bei Bedarf reduzieren. Vollständiger, eingefrorener Inhalt für Beta. |
| 7a · Beta und inhaltlich fertiger Kandidat | Bedienbarkeit, Lesbarkeit, optionale Hilfen, Replays, Profiling und Fehlerkorrekturen. Rechte an Grafik, Audio, Fonts und Software klären. | Versionierter Windows-Kandidat und Simulator-Abnahme, dokumentierte bekannte Einschränkungen; keine offenen kritischen Fehler. Kernloop, Content, Balance und Nutzerfeedback sind abgenommen. Erst hier die Kostenentscheidung vorlegen. |
| 7b · Eigenständiges iOS-Release und Stores | Nach gesonderter Freigabe Mitgliedschaft, Signierung, internen TestFlight-Build und dauerhafte IPA-Ablage anschließen. Store-Veröffentlichung und Steam separat freigeben. | Tatsächliche Installation auf iPhone 16 und Update auf zweiten Build mit erhaltenem Spielstand; nativer Leistungstest auf iPhone 16 und iPad M1. Archiv, Prüfsumme, Changelog, Testanweisung und Installationszugang gehören zur Versionsakte. |

Die Gates beschreiben Abnahmebedingungen. Den Status mit Testdatum, Commit, Plattform und Beleg führt das Projekt-Dashboard. Ein offener Geräteversuch wird mit dem exakten fehlenden Nachweis geführt. Ein durchgeführter Code- oder Simulatortest darf dort keinen erfolgreichen Gerätetest ersetzen.

## Inhaltskorridor und Entscheidungspunkte

Ziele zum Abschätzen der Produktionslast. Die Einheiten sind verschieden: ein Boss kann mehr Aufwand als mehrere Gegenstände verursachen. Die Spalten sind kumulativ. Anzahl der Bahnen bezeichnet validierte, handgebaute Grundrisse. Ein geänderter Seed oder Zahlenwert zählt nicht als eigene Bahn.

| Einheit | Vertical Slice | Alpha | Vollversion · Arbeitskorridor |
|---|---:|---:|---:|
| Spielbare Charakterprofile | 1 | 2 | 3–5 |
| Start-Builds / im Spieltest unterscheidbare Endbuilds | 2 / 2 | 3 / 4 | 4–6 / 6–10 |
| Passive Gegenstände / aktive Fähigkeiten | 6 / 2 | 18 / 4 | 36–60 / 6–10 |
| Sinnvolle Aufwertungen bzw. Verzweigungen | 3 | 8–12 | 16–28 |
| Biome / Bahngrundrisse | 1 / 4–6 | 2 / 12–18 | 3–4 / 24–40 |
| Eigenständige Hindernis-/Gegnerverhalten / Bosse | 3 / 1 | 6–8 / 2 | 10–16 / 3–4 |
| Ereignisse / Auftragstypen | 2 / 3 | 4 / 6 | 8–14 / 10–16 |
| Schwierigkeitsstufen / alternative Modi | 1 / 0 | 2 / 0 | 3–5 / 0–1 |
| Run-Dauer, Zielwert | 8–12 min | 15–25 min | 20–35 min |

Freischaltungen erweitern Funde, Startteile und Golfbag. In der Alpha Exposition und ersten Freischaltmoment messen. In der Vollversion sind 8–16 klar erkennbare Freischaltziele eine Arbeitsannahme; mehrere Inhalte dürfen zusammen freigeschaltet werden. Ein Seed-Modus kommt nur hinzu, sofern stabile versionsgebundene Replays schon vorhanden sind. Vor jeder Mengensteigerung erst prüfen, ob erfahrene Spieler tatsächlich mit verschiedenen Linien, Kosten und Fundentscheidungen gewinnen. Daraus ergibt sich die nächste Stückzahl.

**Arbeitsbudget.** Nach drei ausgelieferten Beispielfunden Zeit für Daten, Code, Bild, Klang, Tests, Review und Nacharbeit je Einheit protokollieren. Formel: verbleibende Stückzahl je Familie × beobachtete Medianzeit plus dokumentierter Integrations- und Spieltestaufwand. Für Bosse und Biome separat kalkulieren. Simulierte Schläge ersetzen weder externe Tester noch Zugang zu Leistungsmessungen. Einen Kalendertag- oder Verkaufsplan erst aus diesen Daten ableiten.

**Stand 3. Dezember 2026.** Phase 1 ist mit dem persönlichen iPhone-Test zu Build 6 abgeschlossen. Phase 2 läuft. Der Vergleich von Direkt-, Banden- und Bremsschlag ist im [Prüfprotokoll](PROBE_RESULTS.md#referenzschläge-für-phase-2) dokumentiert. Der spielbare Vergleich der beiden Startausrüstungen und die Messung auf echter Hardware folgen.
