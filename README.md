# Hafengrün

**0.12.0 · [Spielprobe mit drei Startausrüstungen](docs/releases/0.12.0.md)**

Im Menü „Build-Test · 17“ wählen. Zwölf passive Gegenstände, vier Fähigkeiten und zwei frühe Funde auf den vier bekannten Bahnen. „Neue Hafenrunde“ öffnet die Klassikrunde. Die Spielprobe verwendet Container 4 mit Regel 4 und benötigt zum Fortsetzen mindestens 0.12.0. Persönliche Geräteprüfung und Abnahme stehen aus.

## Build 46 für den persönlichen Test

[GitHub-Prüflauf](https://github.com/BedleBanane10/golfgame/actions/runs/49077452572) · [Versionsakte mit drei Beispielschlägen](docs/releases/0.12.0.md)

| Plattform | GitHub-Aktionsartefakt | Start |
|---|---|---|
| iPhone und iPad | [LiveContainer](https://github.com/BedleBanane10/golfgame/actions/runs/49077452572/artifacts/16660529465) | ZIP entpacken und unsignierte ARM64-IPA in LiveContainer importieren. |
| Windows x64 | [Windows](https://github.com/BedleBanane10/golfgame/actions/runs/49077452572/artifacts/16660374509) | Entpacken und Golf.exe starten. |
| Xogot | [Godot-Projekt](https://github.com/BedleBanane10/golfgame/actions/runs/49077452572/artifacts/16659934031) | Beide ZIP-Ebenen entpacken und HarborLinks/project.godot öffnen. |

GitHub-Aktionsartefakte benötigen eine Anmeldung und bleiben 30 Tage verfügbar. [Frühere Releases](https://github.com/BedleBanane10/golfgame/releases) · [Änderungsverlauf](CHANGELOG.md)

## Golfmechanik seit Build 44

- Kraft in Hundertstelprozent. Die Linie zeigt bis 12 m den freien Weg, danach wächst sie langsamer. Ein bis drei Striche stehen für zunehmende Rollweite.
- Handschuh · einmal pro Bahn auf 27 % bremsen, 75 % senkrechtes Resttempo. Abprall-Ball · 95 % und eine Vorschau. Bandenkompass · eine weitere Reflexion, insgesamt maximal 25 m nach Kontakt. [Messungen und Playtest](docs/KRAFT.md)

- Ziehe entgegen der Schlagrichtung. Auch kurze gültige Züge ändern die Richtung sofort. Die zusätzlichen Winkeltasten und der Feinmodus entfallen.
- Der Stoppring verblasst zwischen 12 und 24 m freier Rollweite. Die kurze Linie bleibt beim Zielen sichtbar.
- Beim Einlochen zählen Eintrittstempo und seitlicher Abstand. Die Hafenkarte bleibt unverändert.

## Teststand

22 Godot-Suiten, 19 Python-Tests, Touch-Sequenzen, Inhaltsprüfung und Referenzschläge bei 30, 60 und 120 FPS bestanden. Alle drei Starter erreichten über Shop und Truhe den Sieg. Der native Windows-Player startete im GitHub-Test. Das Update im iOS-Simulator erhielt die Testmarke. Echte iPhones und iPads, LiveContainer und Xogot sind noch persönlich zu prüfen. Vor einem Downgrade den Spielstand sichern.

## Entwicklung

Projekt mit Godot 4.7.2 Standard öffnen. Für einen lokalen Schnelltest im Projektverzeichnis ausführen.

```sh
godot --headless --import
godot --headless --script tests/milestone.gd
python3 -m unittest discover -s tools/tests
```

Jeder spielbare Build erhält eine unsignierte LiveContainer-IPA. Für reine Spieländerungen mit installierter iOS-Exportvorlage erzeugt `python3 ci/livecontainer.py --build 47` das nächste Paket in `dist/`. Eine freie Buildnummer wählen. Das Werkzeug prüft die Basis-IPA aus Build 42 per SHA-256. Offline ist `--base PFAD` möglich. Bei Änderungen an Engine, Plugins, App-Symbolen oder iOS-Einstellungen den vollständigen Xcode-Build verwenden.

| Frage | Dokument |
|---|---|
| Was läuft schon? | [Changelog](CHANGELOG.md) und [Abnahme](docs/TESTING.md) |
| Was bauen wir? | [Spielentwurf](docs/GDD.md), [Designprinzipien](docs/DESIGN_PILLARS.md), [Vergleich](docs/DESIGN_RESEARCH.md) |
| Was kommt als Nächstes? | [Meilensteine](docs/ROADMAP.md) und [Codex-Aufträge](docs/CODEX_TASKS.md) |
| Wie ergänze ich etwas? | [Architektur](docs/ARCHITECTURE.md), [Content](docs/CONTENT_GUIDE.md), [Balancing](docs/BALANCING.md) |
| Wie wird gebaut? | [Build und Release](docs/BUILD_AND_RELEASE.md), [Kosten](docs/RELEASE_COSTS.md) |
| Warum diese Basis? | [Technologiewahl](docs/TECHNOLOGY.md), [Entscheidungen](docs/DECISIONS.md), [GitHub-Altstand](docs/LEGACY_GITHUB.md), [Tidebreak](docs/LEGACY_TIDEBREAK.md) |

Lokale Prüfung mit godot --headless --script tests/smoke.gd nach Headless-Import und python3 -m unittest discover -s tools/tests. Technische Beiträge richten sich nach [AGENTS.md](AGENTS.md).
