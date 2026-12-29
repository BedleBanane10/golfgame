# Hafengrün · Build 67 · Freigegeben · Kampf und Bergung

Build 67 ist persönlich abgenommen und Latest. Besonders positiv bewertet wurde der Kampf. Spielen → Expedition führt in die kampffreie Bucht. Nur der Testmodus enthält die Schrottkrabbe. Unsignierte IPA ARM64 für LiveContainer.

1. Umgehen. Driver mit 55 % zur türkisen Kugel, dann mit 60 % zur Boje. Alternativ Wedge mit 100 % über den Steg Richtung Muschel spielen.
2. Treffen. Putter mit 100 % von links ins goldene Segment spielen. Auf Rückstoß und Schaden achten. Die Punktlinie ist eine Prognose beim sofortigen Abschlag. Die Krabbe bewegt sich beim Zielen weiter. Pause friert sie ein.
3. Stoß. Putter mit etwa 80 % waagerecht nach rechts spielen, wenn die Krabbe auf Ballhöhe nordwärts läuft. Auf roten Ring und Stoß achten. Bremse oder Schub zum Vergleich einsetzen.
4. Bergen. Nach dem Sieg Messing mit dem Ball berühren. Beide Löcher sichern alle Funde. Bei Erschöpfung per Touch oder X/Y einen Fund retten. Pause → Abbruch verwirft ungesicherte Funde. Keine Clubauszahlung.

Persönliche Geräteabnahme steht aus. Bitte Lesbarkeit, Steuerung und Spielgefühl vor weiteren Gegnern beurteilen.

## Abnahme und Regeln

Hypothese – die goldene Seite macht Positionierung wertvoll, während die kampffreie Route gleich gut spielbar bleibt. Gegen die Clubexpedition vergleichen. Bestanden, wenn Trefferstärke und Vorwarnung lesbar sind, beide Löcher ohne Kampf erreichbar bleiben und der letzte Schlag trotz Ausdauerverlust vollständig läuft. Ab Build 68 übernimmt die normale Expedition diese Kampfregeln.

5 HP, Grundschaden 1, ab 24 Einheiten/s senkrechtem Aufprall +1, goldenes Segment links +1, maximal 3. Streifschläge zählen weniger. Erst nach Trennung um mehr als 0,08 Einheiten wird ein neuer Treffer möglich. Körperradius 3 plus Ballradius 1, über Höhe 2,4 freier Flug. Stoß nach 42 Ticks in Reichweite 9, Impuls 14, eine Ausdauer, danach 240 Ticks Sperre. Bei Ruhe kein Angriff. Temporäre Grafik und lokaler Messingfund ohne Geldwert.

## Reproduktion

Godot 4.7.2, `godot --headless --fixed-fps 60 --script tests/combat.gd`. Seed 65 und jeweils neue Bucht ohne Wartezeit. Die Uhr läuft mit 120 Hz. Bei manueller Eingabe variiert die Patrouillenphase.

- Putter rechts 80 % ergibt Stoß an Tick 104, Rest 8. Rechts 100 % ergibt Treffer an Tick 74, Rest 3 Gegner-HP.
- Dreimal Putter 100 % jeweils direkt auf die aktuelle Krabbenmitte ergibt 4, 2, 0 HP. Genau ein Messingdrop. Putter 70 % zum Drop, sechs Putts 1 % nach rechts, Messing retten und Replay vergleichen.
- Wedge 100 % entlang (51,10), Driver 48 % zum Hauptloch sichert die Muschel. Driver entlang (25,−18) und anschließend zur Boje wie oben ergibt keine Kampfereignisse.

Club nutzt club_bay.v1, Test combat.v2 mit Regel bay.v2. Das frühere gezeitenbucht.v1 bleibt unangetastet und mit bay.v1 lesbar. Keine automatische Übernahme. Nach Stillstand und bei Zielpause wird der Teststand gespeichert. Menü während des Rollens kehrt zum letzten Ruhepunkt zurück. Eingaben, Wartezeiten und Rettung werden als Kommandos rekonstruiert. Vorschau auf einer Kopie, bei ruhigem Ziel mit lebender Krabbe alle sechs Ticks neu berechnet. Zusätzliche CPU-Arbeit beim Zielen, native Frametimes unbekannt.

## Lokaler Prüfstand

Headless-Import und Start erfolgreich, 35 Skripte unter tests/ ohne Fehler, COMBAT_OK, 23 Python-Tests bestanden. Lab und Schlagreplay bei 30, 60 und 120 FPS jeweils LAB_OK und null Replayfehler. TOUCH_SEQUENCES bestanden. Touch und Controller als synthetische Godot-Ereignisse geprüft. Kein Hardwaretest. ci/livecontainer.py --build 67 hat die geprüfte iOS-Laufzeit mit aktualisierten Spieldaten verpackt und ARM64, Metadaten, Archiv und Start der Spieldaten geprüft.
