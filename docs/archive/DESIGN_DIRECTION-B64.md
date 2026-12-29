# Hafengrün – Designrichtung und Abnahmegrenzen
Stand: 16.12.2026. Vom Projektinhaber übergebene Designentscheidungen; ersetzt widersprechende ältere Zielentwürfe. Die spielbaren Regeln des jeweiligen Releases bleiben maßgeblich. Gestaltungskonzepte sind freigegeben, ihre technische Realisierung noch nicht.

## Vision und Spielschleife
Hafengrün verbindet taktisches Golf-Roguelite, humorvolles Story-Adventure, Wiederaufbau eines Küstengolfclubs, spielbare Charaktere und permanente Freischaltungen. Golf bleibt der spielerische Kern: Streckenwahl, Ressourcen und einfach erklärte Ausrüstung erzeugen unterschiedliche Lösungen. Die Inspiration durch Dave the Diver betrifft Atmosphäre, Humor, Wechsel der Spielbereiche, Pixel-Art-Inszenierung und Charakterausdruck; Welt, Geschichte, Figuren, UI, Grafiken, Musik und Inhalte bleiben eigenständig.

Zielschleife: Club besuchen (Dialoge, Quests, Auswahl und Ausrüstung) → Golf-Run (Schläge, Energie, Entscheidungen, Funde) → Rückkehr mit Ergebnissen → sichtbarer Ausbau, neue Möglichkeiten und Storyfortschritt. Der Club ist eine entspannte Strandbar mit eindeutigem Golfclub-Charakter, zugleich Hub für Clubausbau, Quests, Ausrüstung, Platzfreischaltungen, permanente Verbesserungen, Charakterwahl und besondere Ereignisse. Jede Ausbaustufe soll nachvollziehbare optische/atmosphärische Veränderungen haben. Die Wiederbelebung eines legendären Küstengolfturniers ist ein vorläufiges langfristiges Storyziel; Handlung, Kapitel, Währungen, Freischaltbedingungen und konkrete Ausbauökonomie sind offen.

## Abgenommene visuelle Richtung
- 2.5D-Hybrid: stilisierte dreidimensionale Umgebungen, mittlere Pixelstärke, ausdrucksstarke 2D-Pixel-Art-Figuren, moderne Beleuchtung, Wasser und Partikel – abhängig von Geräteleistung und kompatibler Laufzeit.
- Sommerliche maritime Küste, humorvoll übertriebene Animationen und filmische Pixel-Art-Zwischensequenzen. Keine Kopie vorhandener Spielassets.
- Golfbahnen müssen übersichtlich sein; Ball, Hindernisse, Höhen und Ziele klar lesbar. Erst Technik und Lesbarkeit abnehmen, dann finale Umgebungen produzieren.
- Dunkeltürkises HUD, cremefarbene Konturen und Texte, korallfarbener Abschlagbutton, individuelle Pixel-Art-Icons. Durchgehende türkise Energieleiste mit Zahl, drei aktive Plätze mit Energiekosten, Golfbag und separates Statistikfenster. Bewährte Touch-Steuerung und Spielgefühl erhalten. Die Designs sind Orientierung, nicht die Behauptung, dass Build 51 sie bereits vollständig enthält.

## Charaktere
Vorläufige Besetzung (IDs sind vorgeschlagene stabile technische Kennungen, kein finaler Content-Vertrag):
| ID | Name | Konzept |
|---|---|---|
| char.sam | Sam | ehemaliger Saisonarbeiter |
| char.rosi | Rosi | pensionierte Fährkapitänin |
| char.fiete | Fiete | begeisterter Hobby-Naturfilmer |
| char.nia | Nia | ehemalige Veranstaltungs-DJane |
| char.oskar | Oskar | überkorrekter Golfclub-Inspektor |
| char.renzo | Renzo | entspannter Musiker mit unerwarteter Golfleidenschaft |

Renzos optische Richtung ist abgenommen (subtile visuelle Anspielung auf RIN, eigenständige fiktive Figur; keine Darstellung des Künstlers als solcher); Name vorläufig. Andere Figuren, Fähigkeiten, Hintergründe, Beziehungen und Quests werden weiterentwickelt. Figuren humorvoll, liebenswert und unverwechselbar. Charaktervorteile einfach, eigenständig und mit diversen Builds kombinierbar; keine Pflicht-Itemketten. Stabile IDs unabhängig von Anzeigenamen, lokalisierbare Texte und separate visuelle/audio Referenzen. Erst zwei kontrastierende Profile im Vertical Slice erproben; nicht alle sechs sofort implementieren.

## Gameplay-Vertrag und 3D-Entscheidung
Build 50 ist positiv bewertet; Build 51 ist technische Foundation-Testversion. Regeln: universelle türkisfarbene Energiekugeln, Münzen getrennt, 2/6 Basisenergie pro Schlag, passive Statistikwerte separat, drei sichtbare aktive Slots gemäß Regel 7. Keine Rückkehr zu geschwindigkeitsabhängigen Itemtexten oder verschachtelten Aufladebedingungen. Der Bremshandschuh ist die Referenz für verständliches aktives Eingreifen. Aktive Slot-Tauschregeln aus Build 51 bleiben bis zur persönlichen Prüfung experimentell.

Echte 3D-Physik ist eine priorisierte Untersuchung, keine bereits getroffene Migrationsentscheidung: Höhen, Gefälle, Rampen/Flug, Brücken/übereinanderliegende Wege, Abgründe und vertikale Abkürzungen. Standardkamera erhöht/schräg; Vergleichskameras experimentell. Erst isolierte Testbahn, reproduzierbare Simulation, iPhone/iPad-Gerätefeedback und persönliche Freigabe. 2D-Spiel und Spielstände nicht vorzeitig ersetzen.

## Zuständigkeiten und Übergabe
Designbereich: Art Direction, Charaktere, UI/UX (Golfbag, Shop, Clubverwaltung, Charakterwahl), Grafik, Sound/Musik, Animation, Zwischensequenzen, Art Bible, visuelle QA. Management: Roadmap, Architektur, Prioritäten, Codex-Aufträge, Gameplay-/Story-/Designintegration, technische QA, Release. Projektinhaber entscheidet über kreative und technische Gates. Codex programmiert und liefert nachvollziehbare Tests/Builds. Design arbeitet parallel an Konzepten, UI und Audio-Richtung; finale Golfbahn-Assets bis 3D-Entscheidung zurückstellen. Asset-Übergaben erhalten stabile Asset-ID, Status (Konzept/abgenommen/implementiert), Format, Herkunft/Rechte, Zielszene, Maße/Skalierung, animierte Zustände und Abnahmeschritte. Verbindliche Art Bible folgt aus dem Designbereich; Konzeptbilder sind nicht in diesem Doku-Commit enthalten.

## Spätere technische Grenzen
Run-Zustand, dauerhafte Spieler-/Clubdaten und Einstellungen getrennt; Abschlussbelohnungen idempotent, versionsgebundene Migrationen und klare Persistenz. Hub/Quest/Story/Charaktere referenzieren IDs und Ereignisse, nicht UI-Nodes oder konkrete Physik. Permanenter Fortschritt darf Runs nicht trivial machen; Freischaltungen zuerst als neue Möglichkeiten testen, Zahlenvorteile separat abnehmen. Keine zusätzliche Währung oder komplexe Storyengine ohne ersten konkreten Anwendungsfall.
