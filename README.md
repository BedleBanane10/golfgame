# Harbor Links · Golf-Roguelite

## Hafengrün · 0.9.0

[Die erste Hafenrunde](docs/releases/0.9.0.md) führt über vier Bahnen bis zur Schleuse. [Versionsakte](docs/releases/HAFENRUNDE.md) · [Downloads zu Build 35](https://github.com/BedleBanane10/golfgame/releases/tag/v0.9.0-build.35)

## Frühere Prüfstände

Hafengrün ist die erste spielbare Messbahn. Am Abschlag zwischen Bremshandschuh und Abprall-Ball wählen. Der Handschuh bremst einmal je Bahn. Der goldene Ball erhält an der Bande mehr Schwung. „Bandenlinie“ stellt für beide denselben Versuch ein. [Kurztest 0.2.0](docs/releases/0.2.0.md) Vier Schläge, Banden und ein erreichbares Loch genügen, um Eingabe, Stoppen und Neustart zu beurteilen. Der langfristige Entwurf verbindet erreichbare Golfwege mit Routenwahl und Build-Synergien.

In 0.3.0 lässt sich am Tee ein freiwilliger Auftrag wählen. Ein Stopp auf der markierten Fläche bringt zwei Münzen oder einen zusätzlichen Schlag. [Zonenstopp ausprobieren](docs/releases/0.3.0.md)
[0.5.0 · Planungshalt und Kai testen](docs/releases/0.5.0.md)


## Schnellstart

Godot **4.7.2 Standard**. Projekt am Root öffnen oder dort godot starten. Auf iPhone/iPad das kleine Projektpaket in Dateien entpacken, den Projektordner in den lokalen Xogot-Ordner kopieren, im Projektmanager öffnen und ▶ drücken. Kleine Projekte können in Xogot Lite laufen. Drittanbieter-Host und eigenständig signierte App haben eigene Abnahmen. Die Paketgröße und Engine-Version sind im Testprotokoll festzuhalten.

| Frage | Dokument |
|---|---|
| Was läuft schon? | [Changelog](CHANGELOG.md) und [Abnahme](docs/TESTING.md) |
| Was bauen wir? | [Spielentwurf](docs/GDD.md), [Designprinzipien](docs/DESIGN_PILLARS.md), [Vergleich](docs/DESIGN_RESEARCH.md) |
| Was kommt als Nächstes? | [Meilensteine](docs/ROADMAP.md) und [Codex-Aufträge](docs/CODEX_TASKS.md) |
| Wie ergänze ich etwas? | [Architektur](docs/ARCHITECTURE.md), [Content](docs/CONTENT_GUIDE.md), [Balancing](docs/BALANCING.md) |
| Wie wird gebaut? | [Build und Release](docs/BUILD_AND_RELEASE.md), [Kosten](docs/RELEASE_COSTS.md) |
| Warum diese Basis? | [Technologiewahl](docs/TECHNOLOGY.md), [Entscheidungen](docs/DECISIONS.md), [GitHub-Altstand](docs/LEGACY_GITHUB.md), [Tidebreak](docs/LEGACY_TIDEBREAK.md) |

Lokale Prüfung mit godot --headless --script tests/smoke.gd nach Headless-Import und python3 -m unittest discover -s tools/tests. Technische Beiträge richten sich nach [AGENTS.md](AGENTS.md).
