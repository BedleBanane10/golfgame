# Hafengrün

**Entwicklungsstand 0.11.0 · lokaler Build 43**

Die bekannte Vier-Bahnen-Runde verwendet für neue Runs einen [Effektkatalog](docs/CONTENT_GUIDE.md) und versionierte Fähigkeitsaktionen. Die Angebote, Schlagregeln und Startausrüstungen bleiben gleich. Der Umbau umfasst noch keine zusätzlichen Items oder längeren Routen. Alte Runs behalten ihre Regeln. Neue Spielstände benötigen 0.11.0 oder neuer. Vor einem Downgrade den Spielstand sichern.

Lokale Prüfung von Build 43 mit Godot 4.7.2 unter Linux bestanden. 18 Godot-Suiten, 18 Python-Tests, Touchfolgen, Replays bei 30/60/120 FPS und 840 Strategieläufe. Die 512 Wertevergleiche stimmen mit Regelversion 2 überein. Vorschau p95 lokal 0,050 ms. Die Pakete für LiveContainer, Windows und Xogot liegen nach dem Export unter `dist/`. Gerätetest und Start unter Windows stehen für diesen Build aus.

**Veröffentlichte Version 0.10.0 · Build 42** &nbsp; [Aktuelles GitHub-Release](https://github.com/BedleBanane10/golfgame/releases/latest)

Vier Bahnen, acht Startschläge und eine Entscheidung am Kai. Spiele ins obere Loch, um im einzigen Shop der Runde einzukaufen, oder nimm unten die Truhe mit einem kostenlosen Fund. An der Schleuse brauchst du mindestens zwei Schläge zum Öffnen und Einlochen.

## Spielen

| Plattform | Download | Start |
|---|---|---|
| iPhone und iPad | [LiveContainer-IPA](https://github.com/BedleBanane10/golfgame/releases/download/v0.10.0-build.42/Hafengruen-0.10.0-Build-42-LiveContainer.ipa) | Unsignierte ARM64-IPA in LiveContainer importieren. |
| Windows x64 | [Windows-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.10.0-build.42/Hafengruen-0.10.0-Build-42-Windows.zip) | Entpacken und Golf.exe starten. |
| Xogot | [Godot-Projekt](https://github.com/BedleBanane10/golfgame/releases/download/v0.10.0-build.42/Hafengruen-0.10.0-Build-42-Xogot.zip) | Entpacken und HarborLinks/project.godot in Xogot öffnen. |

[SHA-256-Prüfsummen](https://github.com/BedleBanane10/golfgame/releases/download/v0.10.0-build.42/SHA256SUMS.txt) · [Änderungsverlauf](CHANGELOG.md)

## Neu in 0.10.0

- Ziehe entgegen der Schlagrichtung. Mit **Fein** korrigierst du den Winkel bei gleichbleibender Kraft.
- Der Ring zeigt den freien Stopp ohne Bremse. Die Raute markiert den ersten Bandenkontakt.
- Auf der Hafenkarte kannst du die Route vormerken. Am Planungshalt lässt „Keine“ die direkte Linie zum Shop frei.
- Vergleiche dauerhafte Änderungen vor der Annahme. Kostenlose Funde kannst du ablehnen.
- Nach dem Kai bringen Aufträge Schläge oder mehr Auswahl beim nächsten Fund. Laufende 0.9-Runden behalten ihre Regeln.

## Teststand

Build 42 bestand 17 Godot-Testsuiten und 15 Python-Tests. Die [Auswertung](docs/MILESTONE_010.md) umfasst 36.000 simulierte Runs. Der [GitHub-Build 42](https://github.com/BedleBanane10/golfgame/actions/runs/49030324079) hat die ARM64-IPA mit Xcode gebaut und den Windows-Start sowie das Update im iOS-Simulator erfolgreich geprüft. Die veröffentlichten Download-Dateien wurden erneut geladen und mit den SHA-256-Prüfsummen abgeglichen. Tests in LiveContainer auf echten Geräten und der menschliche Playtest stehen noch aus.

## Entwicklung

Projekt mit Godot 4.7.2 Standard öffnen. Für einen lokalen Schnelltest im Projektverzeichnis ausführen.

```sh
godot --headless --import
godot --headless --script tests/milestone.gd
python3 -m unittest discover -s tools/tests
```

Jeder spielbare Build erhält eine unsignierte LiveContainer-IPA. Für reine Spieländerungen mit installierter iOS-Exportvorlage erzeugt `python3 ci/livecontainer.py --build 43` das nächste Paket in `dist/`. Eine freie Buildnummer wählen. Das Werkzeug prüft die Basis-IPA aus Build 42 per SHA-256. Offline ist `--base PFAD` möglich. Bei Änderungen an Engine, Plugins, App-Symbolen oder iOS-Einstellungen den vollständigen Xcode-Build verwenden.

| Frage | Dokument |
|---|---|
| Was läuft schon? | [Changelog](CHANGELOG.md) und [Abnahme](docs/TESTING.md) |
| Was bauen wir? | [Spielentwurf](docs/GDD.md), [Designprinzipien](docs/DESIGN_PILLARS.md), [Vergleich](docs/DESIGN_RESEARCH.md) |
| Was kommt als Nächstes? | [Meilensteine](docs/ROADMAP.md) und [Codex-Aufträge](docs/CODEX_TASKS.md) |
| Wie ergänze ich etwas? | [Architektur](docs/ARCHITECTURE.md), [Content](docs/CONTENT_GUIDE.md), [Balancing](docs/BALANCING.md) |
| Wie wird gebaut? | [Build und Release](docs/BUILD_AND_RELEASE.md), [Kosten](docs/RELEASE_COSTS.md) |
| Warum diese Basis? | [Technologiewahl](docs/TECHNOLOGY.md), [Entscheidungen](docs/DECISIONS.md), [GitHub-Altstand](docs/LEGACY_GITHUB.md), [Tidebreak](docs/LEGACY_TIDEBREAK.md) |

Lokale Prüfung mit godot --headless --script tests/smoke.gd nach Headless-Import und python3 -m unittest discover -s tools/tests. Technische Beiträge richten sich nach [AGENTS.md](AGENTS.md).
