# Hafengrün

[Gemeinsamer Projektstand · B81 im Gerätetest, B69 freigegeben](docs/PROJEKTSTATUS.md)

**Tee & Tide** · [Erkundung und Abnahmen](docs/ROADMAP.md) · [Nächste Codex-Aufträge](docs/ERKUNDUNG.md)

| Stand | LiveContainer · ARM64 · unsigniert | Prüfsummen |
|---|---|---|
| [Freigegeben · Build 69](https://github.com/BedleBanane10/golfgame/releases/tag/v0.29.0-build.69) · Wanderflut | [IPA 0.29.0](https://github.com/BedleBanane10/golfgame/releases/download/v0.29.0-build.69/Hafengruen-B69.ipa) | [SHA256](https://github.com/BedleBanane10/golfgame/releases/download/v0.29.0-build.69/SHA256SUMS.txt) |
| [Test · Build 81](https://github.com/BedleBanane10/golfgame/releases/tag/v0.41.0-build.81) · Physikstabilisierung | [IPA 0.41.0](https://github.com/BedleBanane10/golfgame/releases/download/v0.41.0-build.81/Hafengruen-B81.ipa) | [SHA256](https://github.com/BedleBanane10/golfgame/releases/download/v0.41.0-build.81/SHA256SUMS.txt) |

**Spielen → Expedition** nutzt den persönlich abgenommenen Build 69 mit Wanderflut, Gezeitenbucht und Schrottküste. Am Leuchtturm mit Bonus heimkehren oder mit Upgrade weiterziehen. Die Boje sichert Funde ohne Bonus. Bei Erschöpfung einen Fund retten.

**Testmodus · Physikstabilisierung** startet eine neue Bucht mit Putter und 68 % Kraft. Frei ziehen, zum Ausgangspunkt zurückziehen für 0 %, separat bestätigen. Ein Finger zielt oder dreht im Modus **Umsehen**. Zwei Finger oder der rechte Stick drehen und neigen. Pinch oder L3 mit rechtem Stick vertikal zoomt. Doppeltipp auf das Auge oder R3 zentriert. Die cremefarbene Linie zeigt Rollen durchgehend, Flug und ersten Abpraller gestrichelt. Bei sehr kurzen Schlägen zeigt ein Pfeil am Ballrand die Richtung. Der Ballradius bleibt beim Zoomen gleich.

Der Putter rollt ohne Loft und kann an Kuppen abheben. Der Driver fliegt flach, der Wedge hoch. Die Krabbe zeigt beim Umkreisen vier Ansichten. Der Holzsteg führt über eine Bernsteinmulde. Mit dem Putter von Süden unter die Bohlen spielen oder per Wedge oben landen. Tiefes Wasser kostet zusätzlich zum Schlag einen Ausdauerpunkt, solange noch einer übrig ist. Der helle Kreis zeigt die Aufnahmegrenze.

In der Pause stehen Wiederholung, Ball-, Gegner- und Kamerareset, Sensibilität, Neigung und Linien A bis C bereit. Hier lassen sich Ausdauer und Fähigkeitsenergie einzeln auf unbegrenzt stellen. Nach dem Einschalten einer Spielhilfe bleibt die Runde bis zum Verlassen ohne Speicherung oder Belohnung. [Testfälle und Grenzen](docs/BUILD81.md)

[Tests und Modulvertrag](docs/BUILD69.md) · [Controller und Touch](docs/BUILD66.md) · [Roadmap](docs/ROADMAP.md) · [Changelog](CHANGELOG.md)

Build 81 ist eine GitHub-Vorabversion mit 44 Godot-Suiten und 39 isolierten Kontaktprüfungen. Build 69 bleibt Latest. Geräteabnahme und Messung der Framezeiten stehen aus.
Der [Release-Workflow](.github/workflows/chain.yml) prüft und veröffentlicht die Test-IPA. Lokal entsteht sie mit `GOLF_PACK_ONLY=1 python3 ci/livecontainer.py --build 81`. Zum Prüfen die IPA und SHA256SUMS.txt in denselben Ordner laden und dort `sha256sum -c SHA256SUMS.txt` ausführen.

## Tee & Tide · Art Direction v2.0

Hafengrün bleibt der Name des Golfclubs. Der technische Projektname und alle bestehenden Downloads bleiben unverändert.

- [Art Bible v2.0](docs/art-direction/v2/Art_Bible.md) · [Produktionsauftrag für die Gezeitenbucht](docs/art-direction/v2/Produktion.md) · [Bilder und Klangproben](docs/art-direction/v2/Referenzen.md)
- Zielbild für den nächsten Grafiktest. Kamera, Materialstil und HUD warten auf die Geräteabnahme.

## Art Direction · Archiv Build 69–70

- [Art Bible v1.0](docs/art-direction/Hafengruen_Art_Bible_B69-70.md) – Stil, HUD, modulare Gezeitenbucht, Schrottkrabbe, VFX, Sound und Abnahmekriterien.
- [Art-Direction-Paket (ZIP)](docs/art-direction/Hafengruen_Art_Paket_B69-70.zip) – 5 Konzeptbilder, 16 UI-Icons, 12 VFX-Texturen, 4 Soundproben (WAV/MP3), Assetliste und technische Übergabe.
- Build 69 ist freigegeben. Für Build 70 stehen persönliche Grafik-, Hör- und Geräteabnahme aus.

Die 3D-Modelle entstehen aus den Moduldaten. Icons und WAVs stammen aus dem Paket.

[Abgleich mit dem Modulvertrag von Build 69](docs/BUILD69.md#zuordnung-zur-art-bible-v10) einschließlich Pivot, Sockeln und offenen Geometriefragen.
