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
python3 ci/livecontainer.py --build 61
```

Native checks bietet Windows, Xogot und Xcode/Simulator einzeln per manueller Auswahl. Der manuelle Archivlauf benötigt alle drei und veröffentlicht kein Release.

Erst nach persönlicher Abnahme den Titel von Test auf Freigegeben ändern und das bestehende Release als stabil und Latest markieren. Tag und Downloads bleiben erhalten. Die nächste Version übernimmt die freigegebenen Funktionen, ersetzt die Testpunkte und behält genau einen Testzugang.

Siebenmal auf die Versionszeile tippen öffnet die Entwickleroptionen. Der bisherige 2D-Speicher chain_reaction.v1 bleibt unverändert lesbar. dock_normal.v1 und profile.v1 gehören zum normalen Spiel, dock_pilot.v1 und test-profile.v1 zum Test. Der Speicher prüft Replay und Snapshot, sichert gültige Vorgänger als .bak und schützt unbekannte Versionen.

[Historische Anleitung bis Build 60](archive/BUILD_AND_RELEASE-B60.md)
