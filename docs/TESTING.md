# Prüfen und abnehmen

## Foundation

Zusätzlich zu den vollständigen unten beschriebenen Prüfungen `tests/foundation.gd` für alte Dateien, den Durchlauf mit Tausch, Profilbuchung und Replay verwenden. In der Testvariante im Golfbag „Diagnose“ öffnen und den JSON-Bericht lokal kopieren. `godot --headless --script qa/verify_replay.gd -- PFAD` prüft die Kommandos und SHA-256-Werte nach stabilen Übergängen. Die erste abweichende Prüfung nennt Schlag und Tick am Kontrollpunkt. Sandbox-Berichte enthalten nur Konfiguration und Messungen.

`godot --headless --script qa/chain_runs.gd -- 1000 reference` spielt den Foundation-Vergleich. Den historischen Lauf mit `legacy` wiederholen. Weitere Strategien sind `direct`, `resources`, `purchase`, `upgrade`, `abilities` und `random`. Ergebnisse und Gerätecheck siehe [Build 51](releases/0.17.0.md).

## Regression der Hafenrunde

Nach dem Import alle GDScript-Suiten mit Zeitlimit ausführen. Jede Assertion und jede Skriptfehlermeldung ist ein Fehler, auch bei Exitcode 0.

    for file in tests/*.gd; do
      timeout 60 godot --headless --fixed-fps 60 --script "$file" || exit 1
    done

bench.gd gruppiert vier, zwei oder einen 120-Hz-Tick pro Darstellungsframe. Positionen werden auf 0,001 m gerundet. Phasen, Ereigniszähler und Endzustand müssen identisch sein. rounds.gd prüft Seeds 0–29 physisch, 0–999 strukturell. input_runs.gd sendet Maus-, Touch- und Controllerereignisse ans Fenster. [Geräteanleitung](releases/0.9.0.md).

Für die funktionierende lokale Probe am Repository-Root:

    godot --headless --import
    godot --headless --script tests/smoke.gd
    python3 -m unittest discover -s tools/tests
    python3 tools/validate_content.py
    python3 tools/package_mobile.py dist/Hafengruen.zip

Frischer Pakettest: außerhalb des Repository entpacken und Godot im Ordner HarborLinks mit --headless --import sowie --headless --quit-after 3 starten. Erwartete Ausgabe GOLF_PROBE_READY plus Version. Status vom 2. Dezember: 15/15 Szenen-/Regelprüfungen und 10/10 Python-Tests bestanden, Startmeldung aus frisch entpacktem Testpaket bestätigt. Es wurde kein iPhone berührt.

## Gerätesitzung von drei Minuten

Im Querformat Richtung und Kraft justieren. Erst bei Abschlagen soll der Ball starten. Während der Ball rollt einmal bremsen. Beim nächsten Schlag muss die Ladung verbraucht bleiben. Neu starten, Testmarke setzen, schließen und wieder öffnen. Beim nächsten Build denselben Speicherort nutzen. Im Testjournal Build, Gerät, Eingabe, Treffgenauigkeit des Reglers und gemeinsam mit dem Ball sichtbare Ziellinie melden. Ein Klick aus dem Testskript prüft die Verdrahtung, keine echte Fingerbewegung.

## Messplan und Stoppschwellen (Zielwerte, keine Gerätemessung)

| Gerät/Profil | Budget bei 60 Hz | Zusätzliche Messungen |
|---|---|---|
| iPhone 16, 15 Minuten ohne Laden | 95. Perzentil Framezeit ≤16,7 ms, 99. ≤25 ms | App-Start bis spielbar ≤3 s, Spitzen-RSS ≤300 MiB, 0 schwere thermische Zustände, Helligkeit und Batteriedelta protokollieren |
| iPad Pro M1 | gleicher 60-Hz-Test | zweite Sitzung bei 120 Hz erst nach stabilem 60-Hz-Test, Ziel 8,3 ms; Stift/Controller getrennt |
| Windows integriert, 720p | gleiche 60-Hz-Schwellen | Referenzgerät und Treiber festhalten; CPU- und GPU-Zeiten sowie RAM ≤400 MiB erfassen |
| Windows dedizierte GPU, 1080p | gleiche Schwellen, optional 120 Hz | VSync/FPS-Limit dokumentieren; reproduzierbare Kollisionen mit denselben Eingabefolgen |

Stressszene schrittweise 1, 32 und 128 aktive Objekte. Nach 60 Sekunden Aufwärmen 3 Durchläufe je Seed. Ladezeiten kalt/warm trennen, Physikdauer p95 Ziel 2 ms, Sprite-/Drawcallzahl und Allokationen je Rolltick erfassen. Archivgröße und installierte Größe separat je Release messen. Keine FPS-Aussage aus Headless- oder Simulatorläufen ableiten. Physik braucht tolerant verglichene Endpunkte und Ereignisse, keine ungeprüfte plattformübergreifende Bitidentität.

Vor dem Mini-Run Tests für Bossziel auf letztem Schlag, Prämie genau einmal trotz Laden und alte Saves ergänzen. Fürs Balancing 100+ feste Seeds mit identischer Policy paaren, dann reale Spieler zu Fehlversuchen und Alternativen befragen. Ein Bot kann Sackgassen und Wiederholungsfehler erkennen; Spielgefühl entscheidet der Spieltest.

## Referenzschläge wiederholen

Nach dem Headless-Import die fünf Referenzen durch die Hauptszene spielen lassen: Direkt-, Banden- und Bremsschlag sowie derselbe Zweibandenschlag mit beiden Ausrüstungen. Die erste FPS-Angabe stellt die Engine-Uhr ein. Die zweite ist der Sollwert, gegen den der Test die gezählten Prozessframes vergleicht.

    for fps in 30 60 120; do
      godot --headless --fixed-fps "$fps" --script qa/shots/replay.gd -- "$fps" || exit 1
    done

Die Eingaben, Endzustände, Endschritte und Koordinaten stehen in qa/shots/references.json. Bei einer gewollten Physikänderung zuerst die neuen Pfade und Kontaktzeiten beurteilen und erst anschließend die Referenzen anpassen. Die GitHub-Prüfung „Reference shots“ läuft auf Linux. Änderungen ausschließlich an diesen Testdaten oder am Replay bauen keine neue Spielversion.

## Chain Reaction

Nach dem Import alle tests/*.gd und Python-Tests wie oben ausführen. Für den reproduzierbaren Vergleich `godot --headless --script qa/chain_runs.gd -- 1000` verwenden. [Build 50 und persönliche Abnahme](releases/0.16.0.md) · [Historischer Vergleich](MILESTONE_CHAIN_REACTION.md).
