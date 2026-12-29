# Build und Freigabe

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
python3 ci/livecontainer.py --build 63
```

Native checks bietet Windows, Xogot und Xcode/Simulator einzeln per manueller Auswahl. Der manuelle Archivlauf benötigt alle drei und veröffentlicht kein Release.

Erst nach persönlicher Abnahme den Titel von Test auf Freigegeben ändern und das bestehende Release als stabil und Latest markieren. Tag und Downloads bleiben erhalten. Die nächste Version übernimmt die freigegebenen Funktionen, ersetzt die Testpunkte und behält genau einen Testzugang.

Siebenmal auf die Versionszeile tippen öffnet die Entwickleroptionen. Der bisherige 2D-Speicher chain_reaction.v1 bleibt unverändert lesbar. dock_normal.v1 und profile.v1 gehören zum normalen Spiel, dock_pilot.v1 und test-profile.v1 zum archivierten Test aus 61/62. Diese Dateien bleiben unangetastet und lassen sich in der damaligen Version weiterverwenden. Der Speicher prüft Replay und Snapshot, sichert gültige Vorgänger als .bak und schützt unbekannte Versionen.

[Historische Anleitung bis Build 60](archive/BUILD_AND_RELEASE-B60.md)

## Abnahme · Build 63 · 0.24.0

Build 61 (Menü) und 62 (Hindernisphysik) sind persönlich abgenommen. Neue normale Runs verwenden die Kollisionen und Zielhilfe aus 62. Gespeicherte Schläge behalten ihre Regeln.

## Clubtest

1. Testmodus → Clubhaus → Run starten → Standardball oder Bremsball. Nach einem Schlag App neu öffnen und unter Testmodus fortsetzen.
2. Flipperdock lochen, Fund und Shop nutzen, Folgebahnen spielen. Sieg bringt 3 Clubmarken, Niederlage nach mindestens einer gelochten Bahn 1. Frühes Aus und Abbruch bringen 0.
3. Zum Clubhaus → Ausbau → für 2 Marken bestätigen. Das Kreuz am Schuppen verschwindet. Im nächsten Run den Sprungball wählen.
4. App neu starten und Kasse, Freischaltung und getrennten normalen Spielstand prüfen.

Vorläufige Werte und Geometrie. Headless-Regressionen und Touchsimulation bestanden. Persönliche Abnahme auf iPhone und iPad sowie Messung der Bildzeiten stehen aus. Unsignierte ARM64-IPA für LiveContainer.

### Prüfprotokoll

Godot 4.7.2, Import und Start, 33 Szenen- und Logiktests, 23 Python-Tests und Inhaltsprüfung bestanden. Lab und Schlag-Replays bei 30, 60 und 120 FPS ohne Fehler. Touchfolgen bestanden. Clubbuttons bei 640×360, 780×360 und 640×480 im sichtbaren Bereich und mindestens 44 Einheiten hoch. Neustart durch erneutes Laden der Dateien simuliert. Keine Messung auf Mobilgeräten.

club-run.v1 nutzt Container 8 mit dock62. club-profile.v1 speichert Clubversion 1, Marken, equipment_shed und Run-ID-Belege zusammen per atomarem Austausch mit Sicherung. Nach einem unterbrochenen Abschluss prüft der Hub den letzten terminalen Run vor einem neuen Start. Der Kauf schaltet ausschließlich die Startwahl von float (jump, im Katalog Schwimmball) frei. Die Ereignisse result und upgrade melden gespeicherte Änderungen. Keine Migration der früheren Testkasse.

Abnahmekriterium ist ein erkennbarer Unterschied zwischen vernageltem und repariertem Schuppen und ein dauerhaft verfügbarer Sprungball, auch nach Moduswechsel und Neustart. Bitte zusätzlich die Erreichbarkeit der Tasten an den Displayrändern prüfen.
