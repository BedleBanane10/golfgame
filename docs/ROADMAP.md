# Von der Prüf-App bis zur Veröffentlichung

## Build 63 · Clubhaus zur persönlichen Abnahme

Menü (61) und Hindernisphysik (62) sind abgenommen. Latest ist Build 62. [Clubtest und Prüfprotokoll](BUILD_AND_RELEASE.md) für den ersten permanenten Ausbau. Weitere Ausbauten, Charaktere, Story und Bahnen warten auf persönliche Abnahme von Build 63.

## Aktuelle Roadmap · Designübergabe 16.12.2026
Gültige Prioritäten ab Build 51. [Designrichtung und Zuständigkeiten](DESIGN_DIRECTION.md). Ältere Produktionsmengen und Phasen weiter unten dienen nur als historische Arbeitsannahmen. Keine Serienproduktion finaler Kursassets vor der 3D-Entscheidung.

| Meilenstein | Ziel / Status | Gate |
|---|---|---|
| F0 · Foundation-Referenz | Build 51 (0.17.0) veröffentlicht, Basis für die weitere Entwicklung; Build 50 positiv bewertet. | Vorherige Saves, Drei-Slot-Tausch, Geräteeindruck und Diagnose auf iPhone/iPad prüfen; alte Builds erhalten. |
| P0 · 3D-Labor | Isolierter Versuch auf eigenem Branch und im Testmenü; eine Testbahn mit echter Höhe, Rampen, Brücke, Loch, zwei Kameras, Energie und Aktionen. | [3D-Auftrag](CODEX_TASKS.md#phy-3d-001--isolierte-3d-testbahn), Replays/Regressionen, öffentliche Test-IPA, persönliche Geräteabnahme. 2D bleibt Referenz. |
| P1 · Technische Entscheidung | 2D weiterführen, 3D iterieren oder kontrolliert übernehmen; Physik-, Kamera-, Content-, Renderer- und Save-Verträge festlegen. | Explizite Freigabe, gemessene iPhone/iPad-Leistung, identifizierte Risiken; bei 3D zunächst eine bestehende Linie portieren und vergleichen. |
| F1 · Foundation vervollständigen | Dimensionen und Sim-Adapter nach P1 festigen, registrierte Effekte, versionierte Geometrie/Replay, IDs und Save-Grenzen, flexible Run-Knoten, UI-/Audio-Events und profilbasierte Fortschrittsgrenzen. Vorhandene Foundation wiederverwenden. | Alte Spielstände unverändert lesbar, Testbarer Contentvertrag, stabile Schnittstellen und Release-Pipeline. Keine vorsorgliche Vollarchitektur. |
| V1 · Club-Roguelite Vertical Slice | Ein Clubzustand hinein/raus, ein sichtbares Ausbauziel, ein kurzer Run mit zwei Entscheidungen, kleinem Boss, einer Quest/Begegnung und zwei verschiedenen Charakterprofilen; abgenommene Art/UI/Sound für diesen Ausschnitt. | Durchgehende Club→Run→Rückkehr→Ausbau-Schleife; Spieler verstehen Vorteile/Risiken, keine doppelte Abschlussbelohnung; frisches Profil und Fortsetzung. |
| V2 · Build Evolution / große Hafenrunde | Skaliere verständliche aktive/passive Items, Ausrüstungsentscheidungen, variable Route, Shops, Ereignisse, Gebiete, Bosse. | Reale Unterschiede in Linienwahl; keine dominante Pflichtausrüstung; Angebots-/Strategietests und persönliche Freigabe vor Umfangserhöhung. |
| A · Welt, Story und Club | Weitere Figuren, Quests, filmische Szenen, sichtbare Ausbauphasen, neue Plätze und permanente Freischaltungen; Turnier als möglicher Zielbogen. | Funktionierende Progression vom ersten Run bis zum Ziel, Save-Migration, keine Sackgassen oder trivialisierenden permanenten Vorteile. Umfang nach V1/V2 festlegen. |
| B · Beta/Polish | Balance, Geräteperformance, Barrierearmut, Audio, Animation, Rechte-/Assetprüfung, Stabilität. | Vollständige Gerätenachweise und persönliche Abnahme; Signierung/Store und Kosten erst gesondert freigeben. |

Parallel: Designbereich entwickelt Golfbag, Shop, Clubverwaltung, Charakterwahl, Art Bible, Sound/Musik und visuelle Konzepte. Management koordiniert die Gates; Codex erhält kurze einzeln prüfbare Aufträge (max. 4.000 Zeichen im Zielmodus). Versionen/Buildnummern bei Arbeitsbeginn gegen Releases und Branches prüfen. P0 und P1 blockieren finale Kursproduktion, nicht UI-/Story-Konzepte.

**P0 · [Build 56](https://github.com/BedleBanane10/golfgame/releases/tag/v0.20.0-visual.56)** trennt Bewegung und Kontakte im Visual Lab. Vor der Migrationsentscheidung Spielgefühl gegen Build 55, Gerätezeiten und Sonderfälle an Deckkanten prüfen. Danach können bewegliche Hindernisse, Spin, Ballrotation, zusätzliche Untergründe, Bodensprünge und Lochmodell einzeln bewertet werden. Run-Regel 7 und Latest (Build 46) bleiben bestehen.

**Foundation-Referenz:** [Build 51 Testrelease](https://github.com/BedleBanane10/golfgame/releases/tag/v0.17.0-test.51), Release-Commit `121e7e4`. `development/build-foundation` ist ein älterer Stand, nicht als Basis für Visual Lab verwenden. Die 27 Godot-Suiten, 22 Python-Tests und Release-Hashes aus der Versionsakte sind historische Nachweise, keine neuen Tests dieses Doku-Auftrags.

## Foundation · bisherige technische Abnahme

Build 50 wurde positiv bewertet. FND-001 bis FND-012 sind im lokalen [Build 51](releases/0.17.0.md) gebündelt. FND-013 benötigt noch native und mobile Messungen sowie den persönlichen Vergleich der drei Plätze. FND-014 folgt erst nach Freigabe als stabiles Latest. Neue Inhalte, weitere Seltenheiten, Gebietsfunktionen, Begegnungen und Bosse bleiben zurückgestellt.

## Gameplay-Rework · Referenz

[Build 50](releases/0.16.0.md) fasst SIM-001 bis SIM-006 als einen spielbaren Abschnitt zusammen. Ausgangspunkt ist Build 49 bei `d2ec632`. Der [Auftrag](GAMEPLAY_REWORK.md) ersetzt die widersprüchlichen CR-Vorgaben. Weitere Contentproduktion bleibt bis zur Freigabe zurückgestellt.

| Abschnitt | Ergebnis und Nachweis |
|---|---|
| SIM-001 | Einmalige Kugeln, Schlagreset und Verbrauch für alle Bälle in `tests/chain.gd`. |
| SIM-002 | Zehn wirksame Werte mit Quellen, Grenzen und Glückstest. Datenprüfung in `tools/validate_content.py`. |
| SIM-003 | [Itementscheidungen](CONTENT_GUIDE.md), sechs Bälle und drei Stufen. |
| SIM-004 | Golfbag, Statistikdetails und Vorschauen. `tests/chain_input.gd` und `tests/chain_layout.gd`. |
| SIM-005 | Drei Testbahnen. Direkte Linie, Umweg und Spezialwege in `tests/chain_run.gd`. |
| SIM-006 | [Testprotokoll](releases/0.16.0.md) mit Speicherkompatibilität, Regressionen, Exporten und offenen Geräteprüfungen. |

Für das Experiment gilt die [Release-Ausnahme](BUILD_AND_RELEASE.md). Die stabile Version bleibt Latest.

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

**Historischer Stand 3. Dezember 2026.** Phase 1 ist mit dem persönlichen iPhone-Test zu Build 6 abgeschlossen. Phase 2 läuft. Der Vergleich von Direkt-, Banden- und Bremsschlag ist im [Prüfprotokoll](PROBE_RESULTS.md#referenzschläge-für-phase-2) dokumentiert. Der spielbare Vergleich der beiden Startausrüstungen und die Messung auf echter Hardware folgen.
