# Kraft und Banden · 0.10.2

Hypothese für den Playtest zur bisherigen 6–16-m-Linie aus Build 43. Spieler unterscheiden mittlere und starke Schläge vor dem Loslassen besser, wenn Länge, Farbe und Striche die freie Rollweite abbilden. Der Ring bleibt zwischen 12 und 24 m weich ausgeblendet. Die Zahl in Prozent beschreibt die Eingabe, die Meterangabe den freien Auslauf ohne Hindernis.

Bis 25 % steigt das Tempo proportional. Zwischen 25 und 45 % glättet AimState den Übergang zum linearen Anstieg der Rollweite. Bei 148 m/s Maximum und konstanter Verzögerung a gilt d = v²/(2a). Die Linie wächst bis 12 m direkt, darüber mit 12 + 16(d−12)/(d+48), am Kontakt abgeschnitten. Gold bis Koralle und 1/2/3 Striche ab 0/25/65 % der maximalen Standardweite, sofern genug Platz ist. Ein räumlicher Verlauf wäre bei kurzen Linien kaum lesbar. Auf pulsierende Bewegung verzichten wir, damit das Ziel ruhig bleibt und keine zusätzlichen Dauer-Redraws anfallen.

## Freier Testlauf mit 120 Schritten pro Sekunde

| Eingabe % | m/s | Weg m | Linie m | Weg mit Kork m |
|---|---|---|---|---|
|10|14,80|2,43|2,43|2,12|
|25|37,00|15,21|12,81|13,23|
|45|73,86|60,61|19,16|52,70|
|50|83,37|77,23|20,33|67,15|
|75|120,11|160,30|23,39|139,39|
|100|148,00|243,38|24,71|211,63|

tests/power.gd entfernt für die Messung Wände und Löcher. Alle 12 Endpunkte innerhalb 5 cm, a = 45 bzw. 51,75 m/s². Zusätzlich vier Kombinationen an einer nahen Ecke mit 0/1/2 Reflexionen.

## Ausrüstung

Die Bremse lässt bei 27 % Tempo noch 7,29 % des freien Restwegs, mit Präzision bei 18 % noch 3,24 %. Das hilft bei Zonen und der Lagune. Bei frontalem Kontakt bleiben dem Ball 90,25 % statt 56,25 % Bewegungsenergie. Seitliches Tempo bleibt erhalten. Gehärtet ergibt 98 % Normaltempo, Messing addiert acht Prozentpunkte bis maximal 99 %. Kein Energiegewinn. Der Ball hilft am verbauten Kai und in der Werft. Die geschlossene Schleuse bleibt dynamisch ohne Reflexionsanzeige. Der Kompass ergänzt einen Kontakt, beide teilen 25 m. Maximal zwei zusätzliche Segmentprüfungen, keine Änderung an Saves oder Physik.

Hafenmeister belohnt den erfolgreichen Bandeneinlocher bereits einmal mit zwei Münzen bzw. auf Bahn drei mit einem Schlag und zusätzlicher Auswahl (ersatzweise weiterem Schlag). Keine Prämie pro Kontakt. Im Referenzschlag über zwei Banden locht der Ball ein, der Handschuh stoppt bei (135,79 / 14,50). Beide öffnen die Schleuse in der Build-Matrix (244/244). 19 Godot-Suiten einschließlich Aufträgen, 22/22 Vertragsprüfungen, 15 Python-Tests, Import, Start, Inhaltsprüfung, Touch und Replays bei 30/60/120 fps bestanden.

## Geräteabnahme offen

Build 43 und 44 abwechselnd spielen. Bei verdeckter Meterzahl 25/50/75 % je dreimal schätzen, absolute Abweichung vergleichen. Ziel ist weniger Unterschätzung ohne zusätzliche Fehlputts bei 10 %. Gleiche Marke mit beiden Gegenständen spielen, Zone und Hafenmeister tauschen. Am Kai nahe der Bande ohne Kompass keine Fortsetzung beim Handschuh, mit Ball eine, mit Ball und Kompass in der Ecke zwei. Auf kleinem Bildschirm Zahlen, Touch-Abbruch, Ring, Lochkante und Karte prüfen.
