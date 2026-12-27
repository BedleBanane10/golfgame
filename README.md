# Hafengrün

## 2.5D-Testlauf · 0.23.0 · Build 60 · Vorabversion

[GitHub-Testrelease](https://github.com/BedleBanane10/golfgame/releases/tag/v0.23.0-cr.60) · [LiveContainer-IPA](https://github.com/BedleBanane10/golfgame/releases/download/v0.23.0-cr.60/Hafengruen-0.23.0-Build-60-LiveContainer.ipa) · [Windows-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.23.0-cr.60/Hafengruen-0.23.0-Build-60-Windows.zip) · [Xogot-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.23.0-cr.60/Hafengruen-0.23.0-Build-60-Xogot.zip) · [SHA-256](https://github.com/BedleBanane10/golfgame/releases/download/v0.23.0-cr.60/SHA256SUMS.txt)

Im Hauptmenü **2.5D-Testlauf → Standardball** wählen. Ziehen, loslassen und den Schlag separat bestätigen. Im Flipperdock führt die erhöhte Holzroute an der Münzkette entlang. Die untere Steinroute führt zum Präzisionsfeld. Nach dem Einlochen kommen Fund, Shop und die 2D-Schleuse. **Neuer Run** startet weiterhin die normale 2D-Runde. **Sandbox → Visual Lab** öffnet die Referenzbahnen.

Der Testlauf speichert an ruhenden Übergängen in einer eigenen Datei. Beim Beenden während eines Schlags startet die Wiederaufnahme am letzten gespeicherten Übergang. [Spieltest mit Schlagwerten und Prüfprotokoll](docs/releases/build60.md)

## 2.5D Visual Lab · 0.22.0 · Build 59 · Vorabversion

**[GitHub-Testrelease](https://github.com/BedleBanane10/golfgame/releases/tag/v0.22.0-visual.59)** · [LiveContainer-IPA](https://github.com/BedleBanane10/golfgame/releases/download/v0.22.0-visual.59/Hafengruen-0.22.0-Build-59-LiveContainer.ipa) · [Windows-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.22.0-visual.59/Hafengruen-0.22.0-Build-59-Windows.zip) · [Xogot-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.22.0-visual.59/Hafengruen-0.22.0-Build-59-Xogot.zip) · [SHA-256](https://github.com/BedleBanane10/golfgame/releases/download/v0.22.0-visual.59/SHA256SUMS.txt)

**Sandbox → Visual Lab → Böden** öffnet die [Materialbahn](docs/releases/visual-lab/59-materials.png). Mit 75 % geradeaus im Sand stoppen oder mit rund 53 % die blaugrauen Steinplatten anspielen. „Neu“ startet dieselbe Variante neu, „Küste“ führt zurück zur Referenz. Auch dort rollt der Ball auf dem Holzsteg weiter als auf Grün. Die rechte Auffahrt aus Build 58 bleibt verbunden.

**Sandbox → Visual Lab** zeigt den Ballschatten auf der Bahn, auch in der Senke und beim Sprung. [Unter dem Steg](docs/releases/visual-lab/55-unter-dem-steg.png) bleiben Ball und Zielhilfe durch die auf 30 % ausgeblendeten Planken sichtbar. Nach dem Loslassen bleibt die Richtung bis zum Abschlag, erneutem Zielen oder einem Tipp auf den Ball erhalten. Kurze Züge zeigen drei Richtungspunkte. Kamera und 2D-Spielstände bleiben unverändert.

Tempo und Versatz am ersten Lochkontakt bestimmen, ob der Ball fällt, am Rand entlangläuft oder weiterrollt. Das Einsinken dauert 0,2 Sekunden. Auf Grün kann eine harte Landung einmal nachspringen. An der Senkenkante bleibt ein rollender Ball auf dem Boden.

[Messwerte und Spieltests zu Build 59](docs/releases/visual-lab/59.md) · [Release-Prüfungen](https://github.com/BedleBanane10/golfgame/actions/workflows/chain.yml?query=branch%3Aexperiment%2Fmaterials-59). Vorschau und Schlag verwenden dieselbe Simulation mit 120 Hz. Geräteabnahme und Frametimes auf iPhone und iPad stehen aus.

Nach dem Headless-Import prüft `godot --headless --script tests/lab_physics.gd` 18 Schlagverläufe, Vorschau, Ecken und 1.000 Zufallsschläge. Für den Szenentest `godot --headless --fixed-fps 60 --script qa/lab.gd -- 60` beide FPS-Werte auch auf 30 und 120 setzen.

Die folgenden Abschnitte dokumentieren frühere Vorabversionen und ihre damaligen Menüwege. Build 59 ist die Visual-Lab-Referenz. Die stabile Hafenrunde bleibt als Vergleich verfügbar. [Roadmap](docs/ROADMAP.md)

## Chain Reaction und 3D-Labor · 0.18.1 · Build 53 · Vorabversion

**[GitHub-Testrelease](https://github.com/BedleBanane10/golfgame/releases/tag/v0.18.1-test.53)** · [LiveContainer-IPA](https://github.com/BedleBanane10/golfgame/releases/download/v0.18.1-test.53/Hafengruen-0.18.1-Build-53-LiveContainer.ipa) · [Windows-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.18.1-test.53/Hafengruen-0.18.1-Build-53-Windows.zip) · [Xogot-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.18.1-test.53/Hafengruen-0.18.1-Build-53-Xogot.zip) · [SHA-256](https://github.com/BedleBanane10/golfgame/releases/download/v0.18.1-test.53/SHA256SUMS.txt)

**Neuer Run** öffnet die Ballauswahl für Chain Reaction nach Regel 7. **Run fortsetzen** erscheint für einen gespeicherten Run nach Regel 7. **Sandbox → 3D-Labor** öffnet die Testbahn. Weitere Spielvarianten und das Profil sind aus dem Hauptmenü entfernt. Ältere Chain-Reaction-Spielstände werden beim ersten neuen Run gesondert gesichert. [Prüfprotokoll und Testanleitung](docs/releases/0.18.1.md)

28 Godot-Suiten, 22 Python-Tests und Replays bei 30/60/120 FPS bestanden. Die Downloads und Prüfsummen sind verifiziert. Geräteabnahme offen. [GitHub-Build 53](https://github.com/BedleBanane10/golfgame/actions/runs/49739770944)

## 3D-Labor · 0.18.0 · Build 52 · Vorabversion

**[GitHub-Testrelease](https://github.com/BedleBanane10/golfgame/releases/tag/v0.18.0-3d.52)** · [LiveContainer-IPA](https://github.com/BedleBanane10/golfgame/releases/download/v0.18.0-3d.52/Hafengruen-0.18.0-Build-52-LiveContainer.ipa) · [Windows-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.18.0-3d.52/Hafengruen-0.18.0-Build-52-Windows.zip) · [Xogot-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.18.0-3d.52/Hafengruen-0.18.0-Build-52-Xogot.zip) · [SHA-256](https://github.com/BedleBanane10/golfgame/releases/download/v0.18.0-3d.52/SHA256SUMS.txt)

Unsignierte ARM64-IPA in LiveContainer importieren. **Chain Reaction → Sandbox → 3D-Labor** öffnen, Ball zurückziehen, loslassen und Abschlag drücken. Neu setzt nur die Testbahn zurück. 2D bleibt Referenz. 27 bisherige Suiten und 22 Python-Tests bestanden, 3D-Replays bei 30/60/120 FPS geprüft. [Build und Veröffentlichung](https://github.com/BedleBanane10/golfgame/actions/runs/49737904370) erfolgreich. Alle README-Downloads und SHA-256-Summen geprüft. Geräteabnahme offen. [Messwerte, Grenzen und Testanleitung](docs/releases/0.18.0.md)

## Foundation · 0.17.0 · Build 51 · Testversion

**[GitHub-Testrelease](https://github.com/BedleBanane10/golfgame/releases/tag/v0.17.0-test.51)** · [LiveContainer-IPA](https://github.com/BedleBanane10/golfgame/releases/download/v0.17.0-test.51/Hafengruen-0.17.0-Build-51-LiveContainer.ipa) · [Windows-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.17.0-test.51/Hafengruen-0.17.0-Build-51-Windows.zip) · [Xogot-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.17.0-test.51/Hafengruen-0.17.0-Build-51-Xogot.zip) · [SHA-256](https://github.com/BedleBanane10/golfgame/releases/download/v0.17.0-test.51/SHA256SUMS.txt)

Auf iPhone oder iPad die unsignierte ARM64-IPA in LiveContainer importieren. Die Testversion enthält Sandbox und Diagnose.

**Chain Reaction** öffnet die drei Bahnen mit acht Schlägen. Beim vierten aktiven Fund wählst du, welche Fähigkeit samt Stufen dauerhaft weicht. Abbrechen erhält das Angebot. Einen freien Fund kannst du ablehnen. Passive Gegenstände belegen keinen aktiven Platz. Das lokale Profil zählt abgeschlossene Foundation-Runs und gibt keine Spielvorteile.

Laufende Runs aus Build 49 und 50 behalten ihre Regeln. Die Hafenrunde bleibt separat erreichbar. Vor dem Wechsel auf eine ältere Version die Spieldaten sichern.

**Prüfstand** · 27 Godot-Suiten, 22 Python-Tests, Referenzschläge bei 30/60/120 fps und Touch-Sequenzen bestanden. [GitHub-Build 51](https://github.com/BedleBanane10/golfgame/actions/runs/49640080579) und die SHA-256-Prüfung der öffentlichen Downloads waren erfolgreich. Echte Geräte, die native Windows-Ausführung, der Simulator und die persönliche Spielabnahme stehen aus. [Tests und Grenzen](docs/releases/0.17.0.md)

Die Downloadtabelle führt zur letzten stabilen Hafenrunde. [Vergleichsbuild 50](https://github.com/BedleBanane10/golfgame/releases/tag/v0.16.0-cr.50) · [Testprotokoll](docs/releases/0.16.0.md)

## Entscheidung nach dem Gerätetest

Hafengrün verbindet künftig taktisches Golf, humorvolle Geschichte, Clubwiederaufbau, Charaktere und permanente Freischaltungen. [Abgenommene Designrichtung](docs/DESIGN_DIRECTION.md) · [Aktuelle Roadmap](docs/ROADMAP.md) · [Codex-Auftrag PHY-3D-001](docs/CODEX_TASKS.md#phy-3d-001--isolierte-3d-testbahn). Eine isolierte echte 3D-Testbahn prüft Höhe, Steuerung, Ballphysik, Energie und Geräteleistung. Die Migration ist noch nicht entschieden.

## Stabile Hafenrunde

**0.12.0 · [Spielprobe mit drei Startausrüstungen](docs/releases/0.12.0.md)**

Im Menü „Build-Test · 17“ wählen. Zwölf passive Gegenstände, vier Fähigkeiten und zwei frühe Funde auf den vier bekannten Bahnen. „Neue Hafenrunde“ öffnet die Klassikrunde. Die Spielprobe verwendet Container 4 mit Regel 4 und benötigt zum Fortsetzen mindestens 0.12.0. Persönliche Geräteprüfung und Abnahme stehen aus.

**Spielprobe 0.11.0** · Die kurze Runde übernimmt Steuerung, Zielhilfe und Lochprüfung von Build 44. Sechs passive Gegenstände und zwei Aufwertungen verwenden den Effektkatalog. Neue Spielstände benötigen 0.11.0 oder neuer. Die früheren Downloads bleiben zum Vergleich verfügbar.

**Stabile Version 0.12.0 · Build 46** &nbsp; [Aktuelles GitHub-Release](https://github.com/BedleBanane10/golfgame/releases/latest)

Vier Bahnen, acht Startschläge und eine Entscheidung am Kai. Spiele ins obere Loch, um im einzigen Shop der Runde einzukaufen, oder nimm unten die Truhe mit einem kostenlosen Fund. An der Schleuse brauchst du mindestens zwei Schläge zum Öffnen und Einlochen.

## Spielen

| Plattform | Download | Start |
|---|---|---|
| iPhone und iPad | [LiveContainer-IPA](https://github.com/BedleBanane10/golfgame/releases/download/v0.12.0-build.46/Hafengruen-0.12.0-Build-46-LiveContainer.ipa) | Unsignierte ARM64-IPA in LiveContainer importieren. |
| Windows x64 | [Windows-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.12.0-build.46/Hafengruen-0.12.0-Build-46-Windows.zip) | Entpacken und Golf.exe starten. |
| Xogot | [Godot-Projekt](https://github.com/BedleBanane10/golfgame/releases/download/v0.12.0-build.46/Hafengruen-0.12.0-Build-46-Xogot.zip) | Entpacken und HarborLinks/project.godot in Xogot öffnen. |

[SHA-256-Prüfsummen](https://github.com/BedleBanane10/golfgame/releases/download/v0.12.0-build.46/SHA256SUMS.txt) · [Änderungsverlauf](CHANGELOG.md)

## Entwicklung

Jede Änderung umfasst ein README-Update. Spielbare Versionen werden über [GitHub Releases](https://github.com/BedleBanane10/golfgame/releases) verteilt. Die Downloadtabelle verweist auf die letzte stabile Version. Für Testversionen führen separate HTTPS-Links direkt zu den jeweiligen GitHub-Release-Dateien.

Projekt mit Godot 4.7.2 Standard öffnen. Für einen lokalen Schnelltest im Projektverzeichnis ausführen.

```sh
godot --headless --import
godot --headless --script tests/foundation.gd
python3 -m unittest discover -s tools/tests
```

Jeder spielbare Build erhält eine unsignierte LiveContainer-IPA und SHA256SUMS.txt. Weitere Plattformen nur auf ausdrückliche Anfrage. Für Vorabversionen in `.github/workflows/chain.yml` nur die angeforderte Variable `WINDOWS_BUILD` oder `XOGOT_BUILD` auf die konkrete Buildnummer als Zeichenkette setzen. Bei manuellen nativen Builds und der Archivierung dieselben gewünschten Optionen auswählen. Bestehende Downloads bleiben erhalten.

Die Buildnummer steht in `project.godot`. Für reine Spieländerungen mit installierter iOS-Exportvorlage erzeugt `python3 ci/livecontainer.py --build 60` das nächste Paket in `dist/`. Die Nummer muss mit `project.godot` übereinstimmen. Das Werkzeug prüft die Basis-IPA aus Build 42 per SHA-256. Offline ist `--base PFAD` möglich. Bei Änderungen an Engine, Plugins, App-Symbolen oder iOS-Einstellungen den vollständigen Xcode-Build verwenden.

| Frage | Dokument |
|---|---|
| Was läuft schon? | [Changelog](CHANGELOG.md) und [Abnahme](docs/TESTING.md) |
| Was bauen wir? | [Spielentwurf](docs/GDD.md), [Designprinzipien](docs/DESIGN_PILLARS.md), [Vergleich](docs/DESIGN_RESEARCH.md) |
| Was kommt als Nächstes? | [Meilensteine](docs/ROADMAP.md) und [Codex-Aufträge](docs/CODEX_TASKS.md) |
| Wie ergänze ich etwas? | [Architektur](docs/ARCHITECTURE.md), [Content](docs/CONTENT_GUIDE.md), [Balancing](docs/BALANCING.md) |
| Wie wird gebaut? | [Build und Release](docs/BUILD_AND_RELEASE.md), [Kosten](docs/RELEASE_COSTS.md) |
| Warum diese Basis? | [Technologiewahl](docs/TECHNOLOGY.md), [Entscheidungen](docs/DECISIONS.md), [GitHub-Altstand](docs/LEGACY_GITHUB.md), [Tidebreak](docs/LEGACY_TIDEBREAK.md) |

Lokale Prüfung mit godot --headless --script tests/smoke.gd nach Headless-Import und python3 -m unittest discover -s tools/tests. Technische Beiträge richten sich nach [AGENTS.md](AGENTS.md).
