# Prüfbefund · Hafengrün 0.1.0

| Pfad | Tatsächlicher Befund |
|---|---|
| Linux, Godot 4.7.2 Standard | Headless-Import und Start der Hauptszene erfolgreich. 15 von 15 Modell-/Szenenprüfungen bestanden. |
| Datenprüfung | 10 von 10 automatisierten Python-Prüfungen bestanden. Beide Beispieldefinitionen validiert. |
| Mobiles Projektpaket | In frischem Ordner entpackt, importiert, Szene gestartet. Erwartete Markierung GOLF_PROBE_READY. Test im Xogot-Host auf echtem iPhone und iPad steht aus. |
| Windows | x64-PE-Player mit eingebettetem Spiel exportiert. SHA-256 der lokal ausgelieferten EXE 7254ca1c3730120f531f1625b29b0492e935bccf4919148a5789dcdcca412aae. Windows-Ausführung steht aus. |
| iOS | Erstversuch scheiterte an fehlendem ETC2/ASTC-Import, Folgeversuch an leerem App-Icon. Beides behoben. Erneuter projektreiner Export gelang. Xcode-Projekt, PCK, Iconset, arm64-Gerätelibrary sowie arm64/x86_64-Simulatorlibrary vorhanden. Linux meldete, dass hier keine IPA kompiliert werden kann. |
| Signierung und Geräteabnahme | Kein Xcode-Lauf, kein Simulatorstart, keine signierte IPA, kein TestFlight-Upload, kein bestätigter echter Geräte-/Update-/Performance-Test. |
| GitHub | Lokaler Quellstand und vorbereitete Workflows. Remote-Läufe werden über tatsächliche Job-IDs im Dashboard dokumentiert. |

Der erste Mobile-Download zeigt 0.1.0 · local. Der lokale Windows-Export zeigt 0.1.0 · 1. Im CI die tatsächliche Laufnummer verwenden. Ein Durchlauf mit denselben Dateien in zwei Umgebungen ersetzt keinen Updateversuch mit zwei verschiedenen Builds. Der Hauptzweck der Probe ist das Testen von Steuerung, Transport und Startverhalten. Der GDD beschreibt darüber hinausgehende Zielmechaniken.

## GitHub-Abnahme · Build 4

Commit 42134ae12d65724403fd24f954df7a2b920c5e53, [Plattformlauf](https://github.com/BedleBanane10/golfgame/actions/runs/46861290395). Die obige Tabelle beschreibt die lokalen Prüfungen vor dem ersten Push. GitHub prüfte auf demselben Commit Regeln und Inhaltsdefinitionen, startete die exportierte Windows-EXE bis zur Hauptszene und installierte die App im iOS-Simulator. Der visuelle Test erkannte den Titel „Hafengrün“ und die Schaltfläche „Abschlagen“. Ein Simulator-Screenshot, ein OCR-Protokoll und das Simulator-App-Bundle wurden als Artefakt gesichert. Die Abnahmeschritte auf echter Hardware sowie der Erhalt der Testmarke bei einem Update bleiben offen.

## GitHub-Abnahme · Build 6

Der erste technische Auftrag INF-001 / BUILD-001 ist abgenommen. Der Testkandidat 0.1.0 · 6 stammt vom Hauptzweig, Commit `8a87366538d07692ecb408ad9628287ae3a4a291`. Der GitHub-Lauf vom 2. Dezember 2026 prüfte dieselbe Revision auf allen drei Plattformen. [Lauf 6](https://github.com/BedleBanane10/golfgame/actions/runs/46869282434)

| Prüfung | Ergebnis |
|---|---|
| Regeln und Inhalt | 15/15 Szenen- und Regelprüfungen, 10/10 Inhaltstests. Beide Beispieldefinitionen gültig. |
| Windows x64 | Der exportierte Player startet auf dem Windows-Runner und erreicht die Hauptszene. |
| Update auf dem simulierten iPhone 16 | Die ältere Testfassung 0.0.0 · 1 schreibt ihre Testmarke. Die CI installiert den aktuellen Build über dieselbe App-ID. Vor und nach dessen Start sind die gespeicherten Bytes unverändert. Auf dem Bildschirm stehen gleichzeitig die neue Buildnummer und die alte Marke. [Originalfoto](releases/build-6/simulator.png) · [Textnachweis](releases/build-6/evidence.txt) |
| Paket für Xogot | Das 6.621 Byte große Projekt-ZIP wurde aus dem GitHub-Artefakt entnommen, erneut frisch entpackt und in Godot 4.7.2 gestartet. Hauptszene meldet `GOLF_PROBE_READY 0.1.0 · 6`. SHA-256 des inneren Projekt-ZIP: `7c1ed26810d2435ec323395096158be4c974e9822819a701a226ad2f49c08a52`. |

Der Update-Test war zuvor auf [Build 5 im Pull Request](https://github.com/BedleBanane10/golfgame/actions/runs/46866559327) ebenfalls erfolgreich. Beide Läufe nutzten einen eigenen Simulator und jeweils einen frisch installierten Testvorgänger. Der erste Touch-Test auf einem physischen iPhone und die Leistungsmessungen auf iPhone/iPad stehen aus. Damit ist der letzte Schritt der kostenlosen Phase 1 der persönliche Bedienversuch. Die eigenständig signierte IPA und TestFlight gehören nach Kostenfreigabe zur späteren Distributionsabnahme.

## Abschluss der kostenlosen Prüfphase

Am 3. Dezember 2026 wurde der angeforderte Bedienversuch mit Build 6 in Xogot auf dem physischen iPhone 16 als funktionierend bestätigt. Damit ist Phase 1 abgeschlossen. Messwerte für Frametimes und Eingabeverzögerung sowie der spätere Test einer signierten, eigenständigen App stehen aus.

## Referenzschläge für Phase 2

Dieselbe Hauptszene lief headless bei 30, 60 und 120 simulierten Bildern pro Sekunde mit 120 Physikschritten pro Sekunde. Die Eingaben liefen über die Schlag- und Bremsschaltfläche. In allen neun Kombinationen stimmten der Zwischenpunkt bei Schritt 96 sowie die jeweilige Endlage bis auf höchstens 0,02 Bahnmeter mit der Referenz überein. Ereignisse und Endschritt stimmten exakt.

| Versuch | Eingabe | Ergebnis bei allen drei Takten |
|---|---|---|
| Direkt | −12°, 68 % Kraft | Eingelocht nach 224 Schritten |
| Bande | −45°, 75 % Kraft | Ein Kontakt mit der oberen Bande bei Schritt 70, Stillstand bei (108,25 / 39,11) nach 270 Schritten |
| Bremse | −12°, 68 % Kraft, Bremsen nach 48 Schritten (0,40 s) | Stillstand bei (59,27 / 33,23) nach 108 Schritten, Bremsladung verbraucht |

Auf dem Prüfstand wurde die Anzahl der Prozessframes pro Versuch ebenfalls kontrolliert. Die Szenenläufe messen die Reproduzierbarkeit der Regeln. Das p95-Zeitbudget der Physik auf dem Gerät ist weiterhin offen.

## Abnahme von Build 8

Hafengrün 0.2.0 · 8 wurde aus Commit `a076faf0ca9ff1e0275f92444435f6947dcbae7b` gebaut. Alle drei Jobs des [Plattformlaufs](https://github.com/BedleBanane10/golfgame/actions/runs/46952311261) waren erfolgreich. Die Windows-EXE erreichte die Hauptszene. Der simulierte iPhone-16-Player zeigte nach dem Update die aktuelle Buildnummer, die Ausrüstungswahl und die gespeicherte Marke der Testfassung 0.0.0 · 1. [Simulatorprotokoll](releases/build-8/evidence.txt)

22 Szenen- und Regelprüfungen sowie zehn Inhaltstests bestanden. Fünf Schläge bei je 30, 60 und 120 simulierten Bildern pro Sekunde ergaben 15 bestandene [Referenzversuche](https://github.com/BedleBanane10/golfgame/actions/runs/46952311193). Bei −22° und 81 % Kraft fällt der Abprall-Ball nach zwei Banden ins Loch. Mit dem Handschuh und ohne aktives Bremsen endet der Schlag rund 8,5 Bahnmeter vom Loch entfernt.

Die zusätzliche Touch-Prüfung speist Drücken und Loslassen in den Viewport der Hauptszene im Hoch- und Querformat ein. Sie kontrolliert Auswahl, Voreinstellung und genau einen Abschlag. Die Bremse benötigt eine zweite Berührung. Der Spieltest der neuen Ausrüstung auf einem echten iPhone bleibt offen. [Testanleitung](releases/0.2.0.md)

## Abnahme von Build 10

Hafengrün 0.3.0 · 10, Commit af17fe64f2154f842a5badc644902bf0bf515026. Im [Plattformlauf](https://github.com/BedleBanane10/golfgame/actions/runs/47020736256) bestanden 22 Auftragsprüfungen, 22 bestehende Spielprüfungen und zehn Inhaltstests. Die exportierte Windows-EXE startete. Im iPhone-16-Simulator waren nach dem Update Buildnummer, Auftragsmenü und die ursprüngliche Testmarke sichtbar. [Simulatorprotokoll](releases/build-10/evidence.txt) · [Referenzschläge und Touch](https://github.com/BedleBanane10/golfgame/actions/runs/47020736099)

Das aus dem CI-Artefakt entpackte Xogot-Projekt lief in zwei aufeinanderfolgenden Godot-Prozessen. Der erste erspielte zwei Münzen mit −12° und 42 % Kraft. Der zweite öffnete den gesicherten Stand mit zwei Münzen und drei verbleibenden Schlägen. SHA-256 des 11.637 Byte großen Projekt-ZIP: 5f1354ddf6a414322e03e6d18abdbb0e288959542d3d27cb54f00d305095a66b.

Für die Abnahme auf dem physischen Gerät stehen die Lesbarkeit der Zonenmarkierung und das Verständnis der Prämie aus. [Kurzer Spieltest](releases/0.3.0.md)
