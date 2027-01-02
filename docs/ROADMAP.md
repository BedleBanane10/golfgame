# Tee & Tide · Erkundung zuerst

## [Build 82](BUILD82.md) · Test

A/B/C, Brückenkontakte und Zielspur am Gerät vergleichen. B69 bleibt Latest.

## [Build 81](BUILD81.md) · Test

Vor P2b die überarbeitete Physik, beide Ebenen des Stegs und die Zielspur auf Geräten abnehmen. Erst danach Flugwerte festlegen. B69 bleibt Latest.

## [Build 80](BUILD80.md) · Test

Vor P2b das Abheben an Kuppen, die Driver-Reichweite, die Orientierung der Krabbe und den Einzug ins Loch auf Geräten abnehmen. B69 bleibt Latest.

## [Build 79](BUILD79.md) · Test

P2a auf den beiden Testkarten prüfen. Mit Grundausrüstung oben und unten spielen, beide Funde heimbringen und Vorschau, Wasserstrafe und Einlochen auf Geräten vergleichen. P2b bleibt offen. B69 bleibt Latest.

## [Build 78](BUILD78.md) · Test

Ziellinie, Zoom, Kamera und Eingaben von B77 persönlich positiv getestet. Nun Orientierung an den Ufern, Verdeckung, Wasser und Steg auf Geräten prüfen. B69 bleibt Latest.

## [Build 77](BUILD77.md) · Test

Erste zusammenhängende Wegwahl, Zoom und räumliche Vorschau sind implementiert. Persönliche Abnahme von Lesbarkeit, Bedienung und Orientierung steht aus. B69 bleibt Latest.

Stand 01.01.2027 · [Aufträge und Prüfkriterien](ERKUNDUNG.md) · [GDD](GDD.md) · [Historie bis 64](archive/ROADMAP-B64.md)

Tee & Tide ist der Spieltitel, Hafengrün der wiederaufzubauende Golfclub. Technische Namen, Pfade, Tags und Releasebezeichnungen bleiben erhalten. Die gemeinsame Übergabe präzisiert [Art Bible v2.0](https://github.com/BedleBanane10/golfgame/blob/61e114a3065bb4d990beef77f3c7d80e7ebd4feb/docs/art-direction/v2/Art_Bible.md) aus [PR 22](https://github.com/BedleBanane10/golfgame/pull/22). v2 führt neue Entwürfe. Vor Integration Abschnitt 4 und Produktionsauftrag entsprechend der Kameraregel unten lesen und angleichen. PR 21 enthält den älteren Entwurf. Nur eigenständige Ergänzungen prüfen.

## Was läuft bereits?

| Nachweis | Grenze |
|---|---|
| [65](BUILD65.md) Schläger, [66](BUILD66.md) Eingaben, [67](BUILD67.md) Krabbe und Bergung, [68](BUILD68.md) Weiterziehen und temporäre Items, [69](BUILD69.md) Wanderflut persönlich abgenommen. 69 ist Latest. | 48 Konfigurationen in zwei Zonen. Leuchtturm mit Bonus oder Weiterreise, Boje ohne Bonus, ein geretteter Fund bei Erschöpfung. Freie Rückreise und nahtlose Region offen. |
| [70](BUILD70.md) Test, 0.30.0, Branch build70 bei 3c22ea5. Normalspiel mit B69-Regeln. Separat 3D-Küste, Wasser, Schatten, Krabbe, Vorschau, HUD und Klang ohne Clubauszahlung. | Gesamtfeld, ebenes Gefälle, keine Unterführung. Grafik, Ton, Leistung und Gerätebedienung persönlich offen. main dokumentiert noch Build 42. |
| [72](BUILD72.md) Perspektivkamera. Felix hat die feste Ansicht von B71 verworfen. | Zielstabilität, Landung, Messingseite und Gerätewerte prüfen. |
| [73](BUILD73.md) Kamera und Immersion auf B72. Eigener Teststand, 3D-Ball, Küstenprobe und Vollbild-HUD. | B72 und B73 offen. Sicht auf hellem Sand, Bedienflächen und Kameraruhe auf dem Gerät prüfen. |
| [76](BUILD76.md) Ballgebundener Rundblick, Flugspur, Küstenkontakt und wiederholbare Schläge auf B75. | A/B/C, Fingerwechsel und Flug am Kartenrand auf iPhone und iPad prüfen. B69 bleibt Latest. |
| [75](BUILD75.md) Stabilisierung von Kamera, Zielhilfe und Kontaktdarstellung auf B74. | Vor weiterer Entwicklung Wandnähe, R3 und Lesbarkeit auf iPhone und iPad abnehmen. B69 bleibt Latest. |
| [74](BUILD74.md) Fehlerkorrekturen auf B73 für Kamera, Vorschau und Eingabe. | Geräteabnahme und Framezeiten offen. B69 bleibt Latest. |
| Dokumentierte B70-Tests mit zwei Seeds, Projektion, Replay und Altstand. | Keine neue Ausführung im Planungs-PR. Ein Rasterpfad in tests/tide.gd beweist noch keine spielbare Route mit Ausdauer. PR 22 liefert Vorlagen, keine Laufzeitfunktionen. |

## Reihenfolge und Freigaben

| Stufe | Ergebnis und Voraussetzung für den nächsten Schritt |
|---|---|
| P0 · Bestand | Referenz und Kantenbefunde in BUILD71 dokumentiert. Gerätewerte ergänzen. |
| P1a · Kamera | Gleiche Geometrie, andere Ansicht. Erst bei identischen Spielereignissen und persönlich überzeugender Sicht auf Ziel, Gefahr und Landung erweitern. |
| P1b · Wegwahl | Wenige nahtlose Module, Abzweig und Wiederanschluss. Stabile Regions-, Modulinstanz-, Objekt- und Entdeckungs-IDs vor zusätzlichen Inhalten. Erst Orientierung prüfen, dann Dichte mit Platzhaltern. |
| P2a · Höhe | Bodenebenen, Übergänge und Kollision vor Modellen. Rampe, Steg oben und unten, Grotte, lokale Verdeckung. |
| P2b · Wasser | Sandbank bei Ebbe, erhöhter Umweg bei Flut, nutzbare Strömung. Hauptloch in allen unterstützten Zuständen mit Grundausrüstung erreichbar. |
| Parallel P1–P2 · Küstenprobe | Ab P0 eine Materialprobe, Krabbenposen, HUD und Klangvergleich separat vorbereiten. Erst nach isoliertem Kameravergleich integrieren. Nur echte Wege zeigen. |
| P3 · Rückreise | Nach Geometrievertrag Zustandsmodell mit Altstand testen. Freie Wahl freigeschalteter Startregionen, benachbarte Reise samt Build und Rückkehr über Schrottküste prüfen. Erst danach Wirtschaft ausbauen. |
| P3 · Ertrag | Run-Münzen, Clubgeld und Materialien trennen. Bergung genau einmal buchen. Sichtbarer Ausbau, stärker kombinierbare Items und Kreaturenvielfalt folgen. |
| P4 · Dauerfortschritt | Begehbare Strandbar mit freier Figur, Dekoration, Ausstellungen, Chronik, Karte, Gerüchte, Quests, spielbare Figuren, Outfits und Story. |
| P5 · Regionen | Erst nach persönlicher Abnahme von Erkundung, Dichte, Rückreise und Geräten weitere Gebiete ausarbeiten. Schrottküste vorher als Gegenprobe nutzen. |

Keine feste nächste Buildnummer. Keine Serienproduktion vor persönlicher Abnahme. Die frühere Reihenfolge Wirtschaft → Club → Figuren ist zurückgestellt.

## Beschlossenes Zielbild

- Expeditionen ausschließlich per Ball. Kurze Putts und lange Flugbahnen bleiben sinnvoll. Gemeinsame Ausdauer, separate Energie, keine Spieler-HP, Momentumleiste oder Schlägerkontingente. Letzten Schlag ausspielen. Keine feste Transportgrenze. Bremse, Schub, Schlagkosten und Eingaben schützen.
- Variante C ersetzt ab B72 den festen Winkel. Perspektivische Ballkamera mit dynamischer Neigung, Abstand und gedämpfter horizontaler Drehung. Beim Zielen horizontal stabil bleiben. Kurze Putts und Abpraller ruhig halten. Keine freie Kamera oder Gesamtkarte.
- Gezeitenbucht mit Leuchtturm, offenen Wiesen, Sandbänken, Hafen, Klippen, Tümpeln und Grotten. Wiedererkennbare Geografie, variable Formen, Wege, Funde, Tiere und seltene Orte. Wanderflut ohne Countdown. Wind, Gefälle, Strömung und Ketten als Werkzeug und Risiko. Nur ausgewählte Objekte veränderbar.
- Optionale Wege über Story, Ausrüstung und Builds. Frühere Regionen bleiben relevant, kein automatisches Mitskalieren. Starke Gegner früh nur mit sichtbarem Fluchtweg und natürlicher Deckung. Kein eigenes Schleichsystem. Aggressive, territoriale, friedliche und reaktive Tiere. Wracks und alte Golfanlagen früh möglich, Anomalien und rätselhafte Ruinen erst im Endgame.
- Dauerhafte Ausrüstung, eskalierende temporäre Builds, gemeinsamer Itempool ohne Pflichtsets. Verständliche Entscheidungen wie beim Bremshandschuh. Pflichtfortschritt garantiert. Gerüchte und Zufall ergänzen ihn. Permanente gemeinsame Küstenchronik für Lebewesen, Quellen, Bauten, Phänomene und Wissen. Separate aufgedeckte Gebietskarte. Trophäen, Fossilien und Artefakte im Club.
- Strandbar mit Golfplatzblick, Leuchtturm, Boombox, Bag und Möwe. Fortsetzen nur mit Spielstand. Dialoge, Porträts und Menüs trennen. Smartphone-Apps, Shop und Bag später gestalten. Creme/Petrol, Wellen-&, Korallflagge und Emblem als Markenrichtung. Vektor, Storeformate, Marken- und Domainprüfung offen.

## Unverbindliche Versuche

Für die ganze Region erst nach P1b 8–15 Minuten ohne Limit, 5–8 Abschnitte, 8–12 Fundorte, 4–8 gewöhnliche Gegner, 1–3 besondere Strukturen und 0–1 außergewöhnliche Begegnungen ausprobieren. Keine Quoten. Winkel, Zeiten, Zoom, 44 pt, Palette, Animationsbildzahlen und 70/20/10-Stileindruck sind Testwerte. 60 FPS sind ein Ziel. Renzo, weitere Tierentwürfe, Ballskins, Eisen und Spezialschläger bleiben Vorschläge. „Bar mit Par“ ist vorläufig fürs Menü akzeptiert. Loop und dynamische Musik offen.
