# Hafengrün · Build 65 · Test · Erkundung

**Basis** ist v0.25.0-build.64 plus Wartung aus PR #19. Spielen verwendet weiterhin das normale Profil, nun mit Ausbau, Aufträgen und Werkstatt. Für einen Vergleich vorher und nachher normalen Fortschritt und Clubkasse prüfen. Frühere Testclubdaten bleiben am bisherigen Ort, ohne Import oder sichtbaren Einstieg in Build 65. Für deren Fortsetzung die bisherige Version mit demselben Datenverzeichnis verwenden.

## Vier Prüfungen

1. **Wege** – Testmodus starten. Die ganze Bucht ist die Übersicht. Auf der Fläche entgegen der Zielrichtung ziehen, loslassen, Vorschau prüfen und separat Abschlag drücken. Für den Nordweg Driver mit rund 55 % auf die türkise Energiekugel richten, dann mit etwa 60 % zur gelben Boje. Zu schnelle Bälle können über das Loch laufen.
2. **Flug** – Aus der Startlage Wedge mit 86 % nach rechts gegen den Steg spielen. Mit voller Kraft leicht abwärts auf die Muschel zielen und die goldene Fluglinie vergleichen. Das Gefälle zieht rollende Bälle südwärts. Die Vorschau gilt ohne nachträgliche Eingriffe.
3. **Fund und Rückkehr** – Muschel am Boden berühren, zum Leuchtturm spielen und das Ergebnis mit der Boje vergleichen. Hauptloch gibt einen lokalen Testbonus, Nebenloch die sichere Rückkehr. Ausdauer mit kurzen Putts verbrauchen und prüfen, ob der letzte Schlag vollständig läuft.
4. **Fortsetzen** – Nach Stillstand über Pause ins Menü, Testmodus erneut öffnen. Während der Bewegung bleibt der letzte Ruhepunkt maßgeblich. Neue Bucht ersetzt das abgeschlossene Ergebnis. Normale Kasse erneut vergleichen.

## Eingabe und Regeln

Touch nutzt die Tasten am unteren Rand. Controller nutzt linken Stick oder Steuerkreuz links/rechts zum Zielen, oben/unten für Kraft, Schultertasten zur Auswahl, A für Abschlag oder neue Bucht am Ergebnis, X für Bremse, Y für Schub, Start für Pause und B im Pausen- oder Ergebnisbild für das Menü.

Ausdauer 10, Putter 1, Wedge 2, Driver 3. Energie startet pro Schlag bei 2, die Kugel lädt einmalig 1 nach. Jede aktive Fähigkeit kostet 1 Energie. Regeln bay.v1 speichern Seed und bestätigte Befehle einschließlich Fähigkeits-Ticks in user://gezeitenbucht.v1. Die Wiederaufnahme spielt die Befehle intern erneut ab. Unbekannte Versionen bleiben geschützt.

## Grenzen

Eine Zone mit Platzhaltern. Der Seed variiert nur die Muschelposition. Keine Wanderflut, Gegner, Weiterreise, Rettungsökonomie oder Auszahlung. Die neue Flugphysik ist auf die Bucht begrenzt. Die vollständige Vorschau kostet zusätzliche Simulation pro Zieländerung. Keine native Geräteprüfung oder Messung der Bildzeiten.

## Lokaler Nachweis

[Prüfbefehle](BUILD_AND_RELEASE.md) mit Godot 4.7.2 unter Linux. Headless-Import und Start, Inhaltsprüfung, 23 Python-Tests und 34 GDScript-Suiten bestanden. LAB_OK und SHOT_REPLAY_DONE mit null Fehlern bei 30, 60 und 120 FPS für die bestehenden QA-Szenarien. TOUCH_SEQUENCES passed. tests/bay.gd prüft separat beide Routen, Kosten, Vorschau-Endpunkte, hohen und niedrigen Flug, Fund, letzte Ausdauer, Energie, gespeicherte Befehle und synthetische Eingaben. Keine Geräteprüfung.

Der iOS-Projektexport warnte vor einer fehlenden Boot-Splash-Eigenschaft und vor dem fehlenden macOS-Xcode-Build. ci/livecontainer.py hat das Datenpaket mit der geprüften unsignierten Laufzeit kombiniert und die IPA inklusive ARM64, Plattform, Version und Pack geprüft. Die lokale IPA vor dem separaten CI-Build hat SHA-256 d1e6d18a15dedd9693b16773c125d215270cfeab5c39c5454b7054b54342498b.

## GitHub Release

[CI-Lauf 52473922556](https://github.com/BedleBanane10/golfgame/actions/runs/52473922556) für fbfa738 hat separat gebaut und veröffentlicht. Die vier direkten README-Downloads wurden erneut abgerufen und beide Prüfsummen bestätigt. Die heruntergeladene Build-65-IPA bestand zusätzlich die Archiv-, Versions-, iOS- und ARM64-Prüfung. Nur IPA und SHA256SUMS.txt im Prerelease. Build 64 bleibt Latest.

Veröffentlichte SHA-256 für Hafengruen-B65.ipa `913f802f9a3c9a2535e0201bc2aad29d2cf9f7717fcf7f5e4a853fc105a7828b`
