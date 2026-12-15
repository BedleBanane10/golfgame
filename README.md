# Hafengrün

## Foundation · Entwicklung

Basis ist Build 50. Die Speicherreferenzen in `tests/fixtures/` decken die bisherigen Chain-Regeln 5 und 6 ab. Die folgenden Downloads bleiben bis zur Freigabe unverändert.

## Gameplay-Rework · 0.16.0 · Build 50

[GitHub-Testrelease](https://github.com/BedleBanane10/golfgame/releases/tag/v0.16.0-cr.50) · [LiveContainer-IPA](https://github.com/BedleBanane10/golfgame/releases/download/v0.16.0-cr.50/Hafengruen-0.16.0-Build-50-LiveContainer.ipa) · [Windows-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.16.0-cr.50/Hafengruen-0.16.0-Build-50-Windows.zip) · [Xogot-ZIP](https://github.com/BedleBanane10/golfgame/releases/download/v0.16.0-cr.50/Hafengruen-0.16.0-Build-50-Xogot.zip) · [SHA-256](https://github.com/BedleBanane10/golfgame/releases/download/v0.16.0-cr.50/SHA256SUMS.txt)

Öffne im Hauptmenü **Chain Reaction · Experiment** und wähle einen Ball für einen neuen Mini-Run. Die drei Bahnen teilen sich acht Schläge. Türkise Kugeln geben Energie, Münzen bezahlen Einkäufe. Im **Golfbag → Statistiken** zeigt ein Tipp die Herkunft jedes Werts. Aufwerten und Verkaufen findest du im Golfbag am Kai. Die Sandbox speichert keine Runden.

Laufende Mini-Runs aus Build 49 verwenden bis zum Ende ihre bisherigen Regeln. Ein neuer Mini-Run ersetzt den alten. Die Hafenrunde bleibt getrennt.

[Spielprobe und Tests](docs/releases/0.16.0.md) · [Auftrag](docs/GAMEPLAY_REWORK.md) · [Roadmap](docs/ROADMAP.md). 26 Godot-Suiten und 20 Python-Tests. Geräteprüfung und persönliche Abnahme offen.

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

## Neu in 0.10.2

- Kraft in Hundertstelprozent. Die Linie zeigt bis 12 m den freien Weg, danach wächst sie langsamer. Ein bis drei Striche stehen für zunehmende Rollweite.
- Handschuh · einmal pro Bahn auf 27 % bremsen, 75 % senkrechtes Resttempo. Abprall-Ball · 95 % und eine Vorschau. Bandenkompass · eine weitere Reflexion, insgesamt maximal 25 m nach Kontakt. [Messungen und Playtest](docs/KRAFT.md)

- Ziehe entgegen der Schlagrichtung. Auch kurze gültige Züge ändern die Richtung sofort. Die zusätzlichen Winkeltasten und der Feinmodus entfallen.
- Der Stoppring verblasst zwischen 12 und 24 m freier Rollweite. Die kurze Linie bleibt beim Zielen sichtbar.
- Beim Einlochen zählen Eintrittstempo und seitlicher Abstand. Die Hafenkarte bleibt unverändert.

## Teststand

19 Godot-Suiten, 15 Python-Tests, Touch-Sequenzen und Referenzschläge mit 30, 60 und 120 fps bestanden. [Vorher-Nachher-Vergleich und Gerätecheck](docs/PUTTS_0101.md) mit 5.760 Putts und einem Spielstand aus Build 42. Die IPA verwendet die geprüfte Xcode-Laufzeit aus Build 42. LiveContainer, Xogot und Windows müssen noch auf den Zielgeräten getestet werden. Vor einem Downgrade den alten Spielstand sichern.

## Entwicklung

Jede Änderung umfasst ein README-Update. Spielbare Versionen werden über [GitHub Releases](https://github.com/BedleBanane10/golfgame/releases) verteilt. Die Downloadtabelle verweist auf die zuletzt veröffentlichte Version.

Projekt mit Godot 4.7.2 Standard öffnen. Für einen lokalen Schnelltest im Projektverzeichnis ausführen.

```sh
godot --headless --import
godot --headless --script tests/milestone.gd
python3 -m unittest discover -s tools/tests
```

Jeder spielbare Build erhält eine unsignierte LiveContainer-IPA. Für reine Spieländerungen mit installierter iOS-Exportvorlage erzeugt `python3 ci/livecontainer.py --build 45` das nächste Paket in `dist/`. Eine freie Buildnummer wählen. Das Werkzeug prüft die Basis-IPA aus Build 42 per SHA-256. Offline ist `--base PFAD` möglich. Bei Änderungen an Engine, Plugins, App-Symbolen oder iOS-Einstellungen den vollständigen Xcode-Build verwenden.

| Frage | Dokument |
|---|---|
| Was läuft schon? | [Changelog](CHANGELOG.md) und [Abnahme](docs/TESTING.md) |
| Was bauen wir? | [Spielentwurf](docs/GDD.md), [Designprinzipien](docs/DESIGN_PILLARS.md), [Vergleich](docs/DESIGN_RESEARCH.md) |
| Was kommt als Nächstes? | [Meilensteine](docs/ROADMAP.md) und [Codex-Aufträge](docs/CODEX_TASKS.md) |
| Wie ergänze ich etwas? | [Architektur](docs/ARCHITECTURE.md), [Content](docs/CONTENT_GUIDE.md), [Balancing](docs/BALANCING.md) |
| Wie wird gebaut? | [Build und Release](docs/BUILD_AND_RELEASE.md), [Kosten](docs/RELEASE_COSTS.md) |
| Warum diese Basis? | [Technologiewahl](docs/TECHNOLOGY.md), [Entscheidungen](docs/DECISIONS.md), [GitHub-Altstand](docs/LEGACY_GITHUB.md), [Tidebreak](docs/LEGACY_TIDEBREAK.md) |

Lokale Prüfung mit godot --headless --script tests/smoke.gd nach Headless-Import und python3 -m unittest discover -s tools/tests. Technische Beiträge richten sich nach [AGENTS.md](AGENTS.md).
