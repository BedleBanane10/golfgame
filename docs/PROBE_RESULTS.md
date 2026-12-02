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
