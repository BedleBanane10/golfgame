# Build und Freigabe

Aktuell gilt [Build 66](BUILD66.md). Frühere Abnahmeberichte unten sind historisch.

Die Metadaten in `project.godot` bestimmen Version, Build, abgenommene Basis, Thema und Testpunkte. Vor dem nächsten Build Remote-Tags und Releases auf die nächste freie fortlaufende Nummer prüfen. README und `ci/chain_release.txt` anpassen. In `chain.yml` den Releasebranch eintragen. Push mit geänderten Release Notes startet die Tests und veröffentlicht ausschließlich die unsignierte ARM64-IPA und SHA256SUMS.txt als Prerelease. CI lädt beides erneut und prüft Hash und Latest.

Lokal mit Godot 4.7.2 aus dem Projektverzeichnis prüfen.

```sh
python3 -m unittest discover -s tools/tests
python3 tools/validate_content.py
godot --headless --import
godot --headless --quit-after 5
for suite in tests/*.gd; do godot --headless --fixed-fps 60 --script "$suite"; done
for fps in 30 60 120; do
  for suite in qa/lab.gd qa/shots/replay.gd; do godot --headless --fixed-fps "$fps" --script "$suite" -- "$fps"; done
done
godot --headless --fixed-fps 60 --script qa/shots/touch.gd
python3 ci/livecontainer.py --build 66
```

Native checks bietet Windows, Xogot und Xcode/Simulator einzeln per manueller Auswahl. Der manuelle Archivlauf benötigt alle drei und veröffentlicht kein Release.

Erst nach persönlicher Abnahme den Titel von Test auf Freigegeben ändern und das bestehende Release als stabil und Latest markieren. Tag und Downloads bleiben erhalten. Die nächste Version übernimmt die freigegebenen Funktionen, ersetzt die Testpunkte und behält genau einen Testzugang.

Siebenmal auf die Versionszeile tippen öffnet die Entwickleroptionen. Der bisherige 2D-Speicher chain_reaction.v1 bleibt unverändert lesbar. dock_normal.v1 und profile.v1 gehören zum normalen Spiel, dock_pilot.v1 und test-profile.v1 zum archivierten Test aus 61/62. Diese Dateien bleiben unangetastet und lassen sich in der damaligen Version weiterverwenden. Der Speicher prüft Replay und Snapshot, sichert gültige Vorgänger als .bak und schützt unbekannte Versionen.

[Historische Anleitung bis Build 60](archive/BUILD_AND_RELEASE-B60.md)

## Persönlich abgenommen · Build 63 · 0.24.0 · Latest

Build 61 (Menü) und 62 (Hindernisphysik) sind persönlich abgenommen. Neue normale Runs verwenden die Kollisionen und Zielhilfe aus 62. Gespeicherte Schläge behalten ihre Regeln.

## Clubtest

1. Testmodus → Clubhaus → Run starten → Standardball oder Bremsball. Nach einem Schlag App neu öffnen und unter Testmodus fortsetzen.
2. Flipperdock lochen, Fund und Shop nutzen, Folgebahnen spielen. Sieg bringt 3 Clubmarken, Niederlage nach mindestens einer gelochten Bahn 1. Frühes Aus und Abbruch bringen 0.
3. Zum Clubhaus → Ausbau → für 2 Marken bestätigen. Das Kreuz am Schuppen verschwindet. Im nächsten Run den Sprungball wählen.
4. App neu starten und Kasse, Freischaltung und getrennten normalen Spielstand prüfen.

Vorläufige Werte und Geometrie. Headless-Regressionen und Touchsimulation bestanden. Persönlich positiv bewertet. Bildzeiten auf Geräten bleiben offen. Unsignierte ARM64-IPA für LiveContainer.

### Prüfprotokoll

Godot 4.7.2, Import und Start, 33 Szenen- und Logiktests, 23 Python-Tests und Inhaltsprüfung bestanden. Lab und Schlag-Replays bei 30, 60 und 120 FPS ohne Fehler. Touchfolgen bestanden. Clubbuttons bei 640×360, 780×360 und 640×480 im sichtbaren Bereich und mindestens 44 Einheiten hoch. Neustart durch erneutes Laden der Dateien simuliert. Keine Messung auf Mobilgeräten.

club-run.v1 nutzt Container 8 mit dock62. club-profile.v1 speichert Clubversion 1, Marken, equipment_shed und Run-ID-Belege zusammen per atomarem Austausch mit Sicherung. Nach einem unterbrochenen Abschluss prüft der Hub den letzten terminalen Run vor einem neuen Start. Der Kauf schaltet ausschließlich die Startwahl von float (jump, im Katalog Schwimmball) frei. Die Ereignisse result und upgrade melden gespeicherte Änderungen. Keine Migration der früheren Testkasse.

Abnahmekriterium ist ein erkennbarer Unterschied zwischen vernageltem und repariertem Schuppen und ein dauerhaft verfügbarer Sprungball, auch nach Moduswechsel und Neustart. Bitte zusätzlich die Erreichbarkeit der Tasten an den Displayrändern prüfen.

## Abnahme offen · Build 64 · 0.25.0

Die freie Reihenfolge soll die erste Investition interessanter machen. Mit Build 63 vergleichen und prüfen, ob Kosten und Nutzen vor dem Kauf verständlich sind und die neuen Gebäude nach dem Kauf erkennbar bleiben. Keine weiteren Ausbauten, Figuren oder Story vor persönlicher Abnahme.

Build 63 ist persönlich abgenommen und bleibt Latest. Spielen öffnet das Clubhaus mit eigener Kasse. Der Testmodus verwendet den bisherigen Club-Teststand weiter.

1. Im Testmodus unter Ausbau Schuppen (2), Schwarzes Brett (2) und Werkstatt (3) in beliebiger Reihenfolge kaufen. Nach Neustart Gebäude und Kasse prüfen.
2. Run starten → Auftrag wählen. Bahn 1 in höchstens 3 Schlägen lochen, 5 Münzen sammeln oder gewinnen. Ohne Auftrag spielen ist jederzeit möglich.
3. Beim Standardball auf Schub wechseln, starten und nach einem Schlag neu öffnen. Auftrag und Fähigkeit beim Fortsetzen prüfen.
4. Regulärer Sieg +3, Niederlage nach gelochter Bahn +1, sonst 0. Erfüllter Auftrag zusätzlich +1. Abbruch immer 0. Kasse nach Neustart und getrennten normalen Fortschritt vergleichen.

Unsignierte ARM64-IPA für LiveContainer. Vorläufige Grafik und Kosten. Persönliche Abnahme und Bildzeitmessung auf iPhone und iPad offen.

### Speicher und Wiederaufnahme

Spielen nutzt profile.v1 und dock_normal.v1. Fehlende Clubdaten werden mit leerer Kasse ergänzt. Testmodus behält club-profile.v1 und club-run.v1 einschließlich alter Käufe und Abschlussbelege. Keine Datenübernahme zwischen Modi. Der Club schreibt Kontostand und Kauf beziehungsweise Abschlussbeleg samt Gesamtbetrag, Auftrags-ID und Bonus gemeinsam. Alte boolesche Belege bleiben gültig.

Container 8 und Regel 7 bleiben erhalten. Nur Starts mit Auftrag oder alternativem Schub verwenden dock64. Das Startkommando fixiert beide Optionen. Replay rekonstruiert den ersten Lochabschluss und positive Münzbuchungen unabhängig von Ausgaben. Der Snapshot prüft die rekonstruierten Werte. Beim Gerätevergleich auch einen alten Run vor und nach der Installation fortsetzen und den Standardball mit einem neuen Schubstart vergleichen.

### Lokale Prüfung

Godot 4.7.2, Import, Start, 33 Godot-Skripte, 23 Python-Tests und zwei Inhaltsdefinitionen bestanden. Physiklabor und Schlag-Replays bei 30, 60 und 120 FPS erfolgreich, Touchfolgen bestanden. Menütests bei 640×360, 780×360 und 640×480. Club- und Menütest nach Erweiterung der Abschlussbelege erneut bestanden. Neustart über erneutes Laden simuliert. Keine Messung der Bildzeiten auf iOS.

### Downloadprüfung

[Release-Lauf 52431305822](https://github.com/BedleBanane10/golfgame/actions/runs/52431305822) für 1c7dfb3 erfolgreich. Die vier direkten README-Downloads für Build 63 und 64 wurden erneut abgerufen. Beide SHA256SUMS.txt stimmen mit den jeweiligen IPAs überein. Build 64 enthält ausschließlich Hafengruen-B64.ipa und SHA256SUMS.txt als Release-Assets. Die heruntergeladene IPA bestand die Archiv-, Versions- und ARM64-Geräteprüfung. Build 63 bleibt Latest.

SHA-256 für Hafengruen-B64.ipa `eb02ed50609012e237d05431dc0f247097300c21dcc318ac705b17a11eb3daf8`
