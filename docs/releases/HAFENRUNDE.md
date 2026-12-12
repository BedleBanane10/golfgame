# Hafenrunde · technische Versionsakte

Stand 12. Dezember 2026. Ausgangspunkt c33fb54 auf main, [Build 20](https://github.com/BedleBanane10/golfgame/actions/runs/48908953846) erfolgreich mit 0.4.0. [Build 19](0.5.0.md) ist trotz kleinerer Nummer der neuere Funktionsstand. Der Release-Tag enthält Version und tatsächliche Laufnummer. Die SHA im Release identifiziert den Quellstand.

| Paket | Stand | Inhalt | Native Prüfung |
|---|---|---|---|
| P0 | 0.5.0 | Planungshalt und Aufbewahrung | [21](https://github.com/BedleBanane10/golfgame/actions/runs/48911391668) |
| P1 | [0.5.1](0.5.1.md) | Gemeinsamer Vorrat und v3 | [41](https://github.com/BedleBanane10/golfgame/actions/runs/48914539156) |
| P2 | [0.5.2](0.5.2.md) | Kontakte und Bossprobe | [39](https://github.com/BedleBanane10/golfgame/actions/runs/48914511469) |
| P3 | [0.6.0](0.6.0.md) | Gabelung | [38](https://github.com/BedleBanane10/golfgame/actions/runs/48914496683) |
| P4 | [0.7.0](0.7.0.md) | Wirtschaft | [34](https://github.com/BedleBanane10/golfgame/actions/runs/48913916147) |
| P5 | [0.7.5](0.7.5.md) | Zwei Routenbahnen | [40](https://github.com/BedleBanane10/golfgame/actions/runs/48914525407) |
| P6 | [0.8.0](0.8.0.md) | Aktiver Wächter | [36](https://github.com/BedleBanane10/golfgame/actions/runs/48913987768) |
| P7 | [0.8.5](0.8.5.md) | Bedienung und Hafenbild | [37](https://github.com/BedleBanane10/golfgame/actions/runs/48913995326) |
| P8 | [0.9.0](0.9.0.md) | Freigabekandidat | [35](https://github.com/BedleBanane10/golfgame/actions/runs/48913987232) |

22–25 wurden beim Korrigieren der Vorgängerszene im Update-Test ersetzt. Das Testprojekt startet zum Setzen der ursprünglichen Marke gezielt die alte Szene. Das Update startet die neue Hauptszene. Bei 26 und 27 erkannte Vision die Schaltfläche, aber die klein gesetzte Versionszeile nicht zuverlässig. Die Prüfungen 34–41 ersetzen 26–33. Sie vergleichen die Menütexte der aktualisierten App mit der installierten Versions- und Buildnummer und dem alten Marker. Zusätzlich werden der sichtbare Menüeintrag im Screenshot und die unveränderten Bytes der Markendatei geprüft.

P0 wurde mit b861aba in main aufgenommen. Die ursprünglichen Pakete von [Build 19](https://github.com/BedleBanane10/golfgame/releases/tag/v0.5.0-build.19) und die [integrierte Fassung 21](https://github.com/BedleBanane10/golfgame/releases/tag/v0.5.0-build.21) besitzen eigene Prüfsummen. Für P8 ist d588edb der geprüfte Quellstand. Alle zehn Archivierungen wurden abgeschlossen. Die acht Stände P1–P8 und die beiden 0.5.0-Builds besitzen jeweils drei geprüfte Downloads und ein eigenes SHA-256-Manifest.

## Dauerhafte Pakete

Die neueste Spielfassung ist 0.9.0, Build 35. Die Nummer gibt die Reihenfolge der CI-Läufe an. Die Quellrevision des Tags steht im jeweiligen Release. Für jeden Stand enthält SHA256SUMS.txt die Hashwerte der drei Downloads.

| Paket | Download | Commit |
|---|---|---|
| Original | [Hafengrün 0.5.0 · Build 19](https://github.com/BedleBanane10/golfgame/releases/tag/v0.5.0-build.19) | 696489db34c8 |
| P0 | [Hafengrün 0.5.0 · Build 21](https://github.com/BedleBanane10/golfgame/releases/tag/v0.5.0-build.21) | a52a795552eb |
| P1 | [Hafengrün 0.5.1 · Build 41](https://github.com/BedleBanane10/golfgame/releases/tag/v0.5.1-build.41) | 2b4657601ffd |
| P2 | [Hafengrün 0.5.2 · Build 39](https://github.com/BedleBanane10/golfgame/releases/tag/v0.5.2-build.39) | 9db58bf55510 |
| P3 | [Hafengrün 0.6.0 · Build 38](https://github.com/BedleBanane10/golfgame/releases/tag/v0.6.0-build.38) | eafae145e422 |
| P4 | [Hafengrün 0.7.0 · Build 34](https://github.com/BedleBanane10/golfgame/releases/tag/v0.7.0-build.34) | 7d744aa19cc3 |
| P5 | [Hafengrün 0.7.5 · Build 40](https://github.com/BedleBanane10/golfgame/releases/tag/v0.7.5-build.40) | e5972807127a |
| P6 | [Hafengrün 0.8.0 · Build 36](https://github.com/BedleBanane10/golfgame/releases/tag/v0.8.0-build.36) | 482f4fa594d2 |
| P7 | [Hafengrün 0.8.5 · Build 37](https://github.com/BedleBanane10/golfgame/releases/tag/v0.8.5-build.37) | cff93e65a0e1 |
| P8 | [Hafengrün 0.9.0 · Build 35](https://github.com/BedleBanane10/golfgame/releases/tag/v0.9.0-build.35) | d588edbad8f9 |

## Lokaler Nachweis

Godot 4.7.2 unter Linux. Import, Projektstart, 22/22 Szenenprüfungen, 22/22 Auftragsprüfungen, Putt- und Lochkantentests, Quay-Migration, Touchsequenzen, Referenzschläge bei 30/60/120, 15 Python-Tests, Inhaltsprüfung und Start aus entpacktem Xogot-Projekt erfolgreich. Die neuen Tests in tests umfassen 1.000 Pläne, 120 physische Durchläufe, vier Vergleichsrunden bei drei Bildraten, Wiederaufnahme, letzte Schläge und UI-Eingaben bis zum Sieg. Die UI-Tests senden synthetische Ereignisse.

Nächster Schritt nach den automatischen Prüfungen ist das getrennte menschliche Spielprotokoll. Gerätefeedback und Messungen werden außerhalb des öffentlichen Repositorys aufbewahrt.
