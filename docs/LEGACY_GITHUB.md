# Befund zum Altprojekt

Stand der Aufnahme 2. Dezember 2026. Das öffentliche Unity-Repository bleibt eigenständig. Der Git-Spiegel ist separat archiviert. Ein neuer Mirror-Klon aus dem Bundle bestand `git fsck --strict` und enthielt dieselben sechs Zweigspitzen und drei Pull-Request-Refs wie die Quelle. 15 erreichbare Commits, keine Tags. SHA-256 des 46.657 Byte großen Bundles: `9ab438ec7c6d6eb556cc8ced1a16cff233f35d5925a171f00b8d432f7a0dfcb4`. Zum Wiederherstellen: `git clone --mirror golf-legacy.bundle restored.git`. Issues, Actions-Logs und Release-Artefakte zählen bei GitHub nicht zu einem Git-Bundle. [Repo](https://github.com/BedleBanane10/golf-rougelite) · [Stand auf main](https://github.com/BedleBanane10/golf-rougelite/tree/e666c569be730eb6eee80c545e3efe113274fe05)

| Zweig | Spitze | Bedeutung |
|---|---|---|
| main | e666c56 | Unity 6000.3.10f1, Bahn, zwei Builds und SideStore-Workflow |
| feat/erste-spielbare-bahn | 59ca336 | Steuerung, feste Simulationsschritte, Vorrat, Geräte-Abnahmeanleitung. PR 1 gemergt. |
| feat/zwei-start-builds | 425711a | Abprall-Ball oder Bremshandschuh. PR 2 gemergt. |
| ci/sidestore-ipa | 1d7160b | Unsigniertes Device-Paket für späteres Signieren beim Import. PR 3 gemergt. |
| ci/ios-testflight | 0102bf5 | Separates Post-Build-Skript für Unity Build Automation. Setzt vorhandene signierte IPA, API-Zugang und Builddienst voraus. |
| ios-signing-request | 1742ae7 | Öffentlicher Certificate Signing Request. Ein CSR allein erteilt keine Signierberechtigung. |

## Was tatsächlich lief

- Der einzige zum Prüfzeitpunkt gelistete Workflow-Lauf scheiterte bei „Check Unity activation settings“. Die drei Prüfwerte für Unity-Lizenz, -E-Mail und -Passwort waren falsch. Checkout und Unity-Export wurden übersprungen, der macOS-Job ebenfalls. Der Lauf hat null Artefakte, das Repository hatte null Releases. Es gibt aus diesem Lauf keine Aussage zur Funktionsfähigkeit von Xcode, Apple-Signierung oder Gerät. [Lauf 46402357311](https://github.com/BedleBanane10/golf-rougelite/actions/runs/46402357311)
- Der Workflow der Hauptlinie ruft Xcode ausdrücklich mit deaktivierter Signierung auf. Selbst ein erfolgreicher Lauf dieses Workflows hätte zusätzliche Schritte in SideStore benötigt. Das TestFlight-Skript liegt ausschließlich auf einem anderen Zweig und setzt einen fertigen Build voraus. [Workflow](https://github.com/BedleBanane10/golf-rougelite/blob/1d7160bf972b090f9205c2c8ecdf68e1ae3c4cdf/.github/workflows/sidestore.yml) · [TestFlight-Skript](https://github.com/BedleBanane10/golf-rougelite/blob/0102bf539a405d824bb97ac269558428ef35a364/ci/upload-testflight.sh)
- Im Code gibt es eine handgebaute Bahn, getrennte Wahl/Richtung/Kraft/Bestätigung, schräge drehbare Kamera, fünf Schläge und Fortsetzen an der Ruhelage. Die horizontale Bewegung läuft in 10-ms-Schritten. Beim Bremshandschuh bleibt einmal pro Bahn 35 % des Tempos, beim Abprall-Ball bleibt beim normalen Bandenkontakt mehr Geschwindigkeit. Der letzte Schlag wird ausgespielt. Zwei Beispielschläge sind für die alten Startwerte dokumentiert: +21°/70 % direkt und +42°/95 % über die Bande ohne Bremse mit Handschuh. Im PR-Bericht sind 18 bestandene Regeltests in einem temporären .NET-8-Harness angegeben. Die im README beschriebenen Tests auf Windows, iOS und iPadOS sind ein Abnahmeplan. [PR 1](https://github.com/BedleBanane10/golf-rougelite/pull/1) · [PR 2](https://github.com/BedleBanane10/golf-rougelite/pull/2) · [PR 3](https://github.com/BedleBanane10/golf-rougelite/pull/3)
- Die markierte Landezone mit Belohnung beim Stillstand steht im GDD. Auf den sechs Branches fehlt eine ausführbare Umsetzung. Ebenso offen sind Schläge als kontenübergreifender Run-Vorrat, echte Routenverzweigung, Shop, Boss und vollständiger Run. Der frühere Safari-Test ist als Feedback nutzbar. Die alte Vorschauadresse und deren Hosting lassen sich aus den Git-Dateien nicht rekonstruieren. [Historisches GDD](https://github.com/BedleBanane10/golf-rougelite/blob/e666c569be730eb6eee80c545e3efe113274fe05/docs/GDD.md)
- Separate Archivquelle **TidebreakGolf.zip**, 140.584 Byte, SHA-256 `250527e7ea2dd9ffd3426c8703b0122ad49bcb967382b9735599ed9efc2ebf43`. Ein eigener Git-Commit `490ca8dd73fc2dbea59b01f0f49ecadfcf2a3911`, kein konfiguriertes Remote. Unity 6000.6.11f1. Eine Hafenbahn mit rundem Hindernis, Banden, vier Schlägen, richtungs-/kraftabhängigem Ziehen und Schlagen beim Loslassen. Bremse pro Schlag, 28 % Restgeschwindigkeit, 120-Hz-Schritt, langsamer Ball kann einlochen. README meldet C#-Kompilierung, Regeltests und 1.000 simulierte Runden. Unity-Lizenzservice verhinderte dort die Play-Mode-Prüfung. Das Archiv enthält weder Gerätebuild noch Distributionsworkflow. Die dokumentierten Simulationen wurden bei dieser Aufnahme nicht neu ausgeführt.

## Bewertung der Entscheidungen

| Kategorie | Ergebnis für den Neustart |
|---|---|
| Bestätigte Designregeln | Physische Zielwahl, kurzer Richtungshinweis, schräge Kamera, explizite Schlagfreigabe und Bremse mit knapper Ladung. Bei widersprüchlichen Prototypen ist der dokumentierte Projektentscheid maßgeblich. |
| Implementierter Umfang | Main und Tidebreak besitzen jeweils eine einzelne Bahn mit unterscheidbaren Regeln. Ein Prototyp dient als Vergleich, die Regeln beider Implementierungen lassen sich nicht zu einem gemeinsamen Nachweis addieren. |
| Diskutiert | Verkauf von Upgrades, Gegenprojektile, konkrete Bossplatte sowie Prämienhöhe brauchen Tests oder Designentscheid. |
| Überholt | Windows zuerst, verbindliche Engine-Festlegung Unity und die SideStore-IPA als Standardrelease wurden durch den Neustart ersetzt. |
| Technische Probleme | Unity-Aktivierung brach den tatsächlichen Build ab. TestFlight wurde im Altbestand nur beschrieben oder als isolierter Uploader vorbereitet. |
| Architekturprobleme | Main kapselt Ball und Rundenregel gut, während die einzige Bahn und die Build-Fallunterscheidung im Code stehen. Neue Items sowie Bahnen erfordern Codeänderungen. Tidebreak koppelt Kursbau, Eingabe, Kamera und HUD in FirstTee.cs. |
| Offene Fragen | Hilft der Timer beim Bremsen auf kleinem Display? Erzeugt physische Zielwahl sinnvolle Unterschiede? Braucht die breite Ablage einen engeren Ruhebonus? Entsprechende A/B-Paare nach der ersten nativen Probe testen. |
| Wiederverwendbar | Regressionsfälle für letzte Schlagauflösung, doppelten Input und Neustart, visuelle Build-Unterscheidung sowie Bahnvergleich aus identischer Ausgangsposition. Historische Winkel nur auf identischer Geometrie als Sollwerte verwenden. |

Der Abgleich erfasst den sichtbaren Repo-Bestand und das gesonderte Archiv. Andere private oder nicht verbundene Arbeiten können über diese Quellen nicht ausgeschlossen werden.
