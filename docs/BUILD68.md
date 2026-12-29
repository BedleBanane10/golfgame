# Hafengrün · Build 68 · Test · Expeditionen

Build 67 ist freigegeben und Latest. Spielen → Expedition übernimmt dessen Kampf und Bergung. Nur der Testmodus enthält die zweite Zone. Unsignierte ARM64-IPA für LiveContainer.

1. Upgrade am türkisen Orb mit Driver 55 % anspielen. Mit den Pfeilen oder LB/RB blättern, die mittlere Taste oder A bestätigt. Golfbag in Pause prüfen. Mit Driver 60 % zur Boje für die sichere Rückkehr ohne Bonus.
2. Neu starten. Wedge 100 % knapp rechts unterhalb der Waagerechten über den Steg, dann Driver etwa 48 % zum Leuchtturm. Heimkehr mit Bonus gegen Weiterziehen vergleichen.
3. Weiterziehen, Upgrade wählen oder überspringen. Ausdauer steigt um fünf bis höchstens zehn. An der Schrottküste mit Driver 77 % über den Südweg zur Boje oder über den Hochsteg zum Leuchtturm spielen.
4. Alternativ am Südweg mit Driver 60 % Bernstein sammeln und die Ausdauer mit kurzen Putts aufbrauchen. Einen Fund aus beiden Zonen retten. Prüfen, ob nach Rückkehr ins Menü die Auswahl erhalten bleibt.

Werte in Klammern sind Testwerte. Keine Clubauszahlung. Persönliche Geräteabnahme steht aus.

## Abnahmekriterium

Machen zusätzlicher Fundwert und ein zweites Upgrade das Risiko attraktiv? Gegen sofortige Heimkehr vergleichen. Vor der Entscheidung sollen möglicher Verlust und Restreichweite klar sein. Die Zone bleibt fest aufgebaut, die Grafik vorläufig. Weltgenerierung, finale Assets und Clubökonomie warten auf persönliche Abnahme.

Stoßkappe gibt pro Stufe einen Schadenspunkt je Treffer, Energiezelle eine zusätzliche Startenergie samt Kapazität und Bergungsmagnet drei Einheiten mehr Fundradius. Der Ring zeigt die Reichweite. Alle Stufen verfallen am Ende. Beim Weiterziehen entfällt der erste Hauptlochbonus. Erst der Leuchtturm an der Küste bringt den höheren Bonus.

## Speicherung

Club nutzt club_bay.v2 mit bay.v2. Eine begonnene club_bay.v1 läuft noch nach alten Regeln zu Ende. gezeitenbucht.v1 und combat.v2 bleiben unberührt. Der Test nutzt expedition.v3 mit bay.v3. Seed, Wartezeiten, Schläge, Fähigkeitsticks und Wahlkommandos rekonstruieren die Expedition. Nach Stillstand und Entscheidungen wird gespeichert. Ein Abbruch während der Bewegung lädt beim nächsten Start den letzten Ruhepunkt.

## Lokale Prüfung

Godot 4.7.2, Headless-Import und Start erfolgreich. Alle 36 Skripte unter tests/ mit --headless --fixed-fps 60 --script bestanden, einschließlich EXPEDITION_OK und COMBAT_OK. 23 Python-Tests und Inhaltsvalidierung bestanden. Lab und Schlagreplay bei 30, 60 und 120 FPS ohne Fehler. TOUCH_SEQUENCES bestanden. Die neuen Entscheidungen wurden über Button-Signale und synthetische Controllerereignisse geprüft. Die Prüfung beider Küstenlöcher nutzt zusätzlich gesetzte Ballpositionen.

ci/livecontainer.py --build 68 hat die geprüfte unsignierte ARM64-Laufzeit mit neuen Spieldaten verpackt und Archiv, Metadaten und Start des Datenpakets geprüft. Kein neuer Xcode-Build unter Linux. Die Vorschau kopiert zusätzliche Statistik- und Funddaten. Native Frametimes, Touch-Zielgrößen und echte Controller sind auf dem Gerät noch zu prüfen.
