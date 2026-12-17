# Architektur

## Visual Lab · 0.20.0 · lab3d-2

`app/lab/course.gd` hält Ballfußpunkt p, Geschwindigkeit v, Lage, Energie und Kommandos. X/Z bilden die Bahn, Y zeigt nach oben. Ein step entspricht 1/120 s. Reihenfolge pro Tick

1. `motion.gd` integriert Flug oder Hang und Rollwiderstand. Gras und Holz behalten 2,8 Einheiten/s². Die Materialtabelle trennt Rollwiderstand, normalen Rückprall, tangentialen Erhalt und Abprallball. Rotation und Spin können später hier aus v und Kontaktimpuls abgeleitet werden.
2. `contacts.gd` sucht den frühesten Treffer entlang der Bewegung mit dem 2D-Kern `sweep.gd` für Pfeiler und Felskanten. Außenflächen verwenden Ebenen. Bei Gleichstand entscheidet die feste Reihenfolge. Bis zu acht Treffer teilen sich die Tickzeit, danach verfällt die Restzeit. Kontaktpunkte enthalten Weltnormale, Material, Objekt, Sekunden seit Simulationsbeginn und Oberflächengeschwindigkeit. Die Antwort arbeitet relativ zur Oberfläche. Für bewegte Objekte fehlt noch die zeitabhängige Geometrie. Normale Rückgabe 0,78 bzw. 1 mit Abprallball, Tangente 1. Holz stoppt die Normalbewegung.
3. Rücksetzung, support und land nutzen das triangulierte Höhenfeld aus `basin.gd`. Die Endprobe wird für Auflage und Neigung wiederverwendet. Landungen bleiben wie in Build 55 tickgenau und ohne Bodensprung. Danach folgen Sammelobjekte, capture (Segmentabstand unter 0,32 bei höchstens 4 Einheiten/s) und Ruhe. Die Höhenprüfung ist keine kontinuierliche Kugelprüfung aller Dreieckskanten. Querbalken bleiben Dekoration.
4. prediction kopiert den schlagrelevanten Zustand und nutzt dieselben Kommandos und Schritte. Die drei kurzen Richtungsmarker in `lab.gd` zeigen wie bisher nur die Eingaberichtung. `coast.gd` liest die Bahn für Schatten und Transparenz. Weder Kamera noch Renderzeit gehen in step ein.

### Vergleich mit Build 55

Die Fälle aus `tests/lab_physics.gd` wurden zuerst auf `0f55971` unter Godot 4.7.2 aufgezeichnet. `qa/build55.json` enthält je Fall Ereignisse mit Tick sowie [Tick, p, v] bei Ereignissen und alle 60 Ticks ab Tick 1. Sekunden = Tick / 120. Gleiche Ereignisse und Ticks, höchstens 0,00002 Einheiten bzw. Einheiten/s wegen Float-Rundung und 0,000001 Kontaktabstand. Keine automatische Aktualisierung. Für zwei Fälle gelten explizit die Daten aus `qa/build56_changes.json`.

| Schlag | Build 55 | Build 56 |
|---|---|---|
| 88 % gerade | Loch Tick 313 | gleich |
| Brücke | Ruhe Tick 529 bei (8,065813 / 0 / −3,025865) | (8,065812 / 0 / −3,025864), gleicher Tick |
| Abprallball an Rampe | Kontakt Tick 19, Ruhe Tick 150 bei Z 1,063317 | Radius greift Tick 14, volle Reflexion bis Tick 187 bei Z 2,518721 |
| Abprallball am Pfeiler | 2 Treffer, Ruhe Tick 132 bei X −0,643132 | Restweg und volle Reflexion, 3 Treffer, Tick 187 bei X −0,818723 |

Seed 55056, 1.000 Schläge ab Tee, alternierende Ballart, maximal 1.500 Ticks. Lokale Headless-Stichprobe inklusive Zustandsprüfung und Initialisierung pro Schlag. Build 55 benötigte 231.507 Ticks mit 10,51 µs/Tick, Build 56 benötigte 231.657 mit 12,47 µs/Tick. Statische Godot-Speicherdifferenz jeweils 0 Byte. Laufzeiten schwanken mit Rechnerlast. Im Szenentest bei 30/60/120 FPS lag p95 für step bei 0,037/0,051/0,044 ms. Keine Geräte- oder GPU-Messung.

## Priorität: isolierter 3D-Versuch (P0, noch keine Migration)
Das aktuelle Modell ist echte, deterministisch getaktete **ebene** Physik, nicht 3D: `Run` instanziiert `HoleSimulation`, Schläge und Snapshots verwenden Vector2; `hole_simulation.gd` und `sweep.gd` behandeln Kapseln/Kreise und flache Ziele. `fairway.gd` projiziert mit Transform2D, `pull_aim.gd` erbt davon, `trajectory_preview.gd` rechnet mit den 2D-Kollisionen. `chain.gd` und `chain_abilities.gd` greifen direkt auf Ballposition, Geschwindigkeit, Oberflächen und Loch zu; der derzeitige Sprung verwendet Ticks, nicht tatsächliche Höhe. `chain_replay.gd` rekonstruiert Run und prüft Checkpoints. Das direkte Austauschen von Vector2 gegen Vector3 würde Physik, Vorschau, UI und historische Replays gleichzeitig gefährden.

| Grenze | Versuch / nach Freigabe |
|---|---|
| Simulation | Eigene Testszene und -zustand, 3D-Weltachsen/Einheiten dokumentieren, fester Tick (120 Hz als Referenz). Native Physik gegen kontrollierten Ansatz bewerten; keine deterministische Bitgleichheit zwischen Plattformen voraussetzen. Zeit-/Kontaktgrenzen, Boden/Luft, Loch, Absturz und Rücksetzung testen. |
| Eingabe/Kamera | Bildschirmzug → Welt-Richtung auf eindeutig definierter Schlag-Ebene, Kraft wie bisher. Stabile schräge Übersicht, zweite Ansicht; Projektion/Vorschau und Ballposition aus derselben Simulation, Kamerabewegung ohne Regelwirkung. |
| Fähigkeiten/Energie | Katalog, IDs, Kosten, Statistikwerte und Buchungsregeln behalten; räumliche Impulse/Sammlung/Locherkennung über kleine dimensionsspezifische Adapter. Kein kompletter Effekt-Refactor, bevor sinnvoller P0-Nachweis besteht. Höhe muss bei Sammlung und Kollision zählen. |
| Geometrie | Getrennt versionierte 3D-Bahn-Daten/Testszene, stabile Objekt-IDs, Materialien, Kollisionsform und sichtbare Meshes abgestimmt. Brücke mit physisch getrennten Ebenen. Keine Konvertierung der bisherigen Bahn-Assets. |
| Replay/Save | 2D-Regeln 5/6/7 inkl. Fixtures unverändert; Testprotokoll separat mit Simulations-, Content- und Engine-Version, Seed, tickgenauen Kommandos und Kontrollpunkten. Exakte Wiederholung in gleicher Umgebung, Toleranzen/Ereignisfolge für geräteübergreifenden Vergleich. Test schreibt nicht in produktive Run- oder Profildateien. |
| Renderer | Vorhandenes GL-Compatibility-Projekt und geprüfte Build-42-Runtime zuerst nutzen. Renderer-/Engine-Wechsel nur durch begründeten Versuchsvergleich und kompatible Exportkette; keine automatischen Wechsel. |
| Profil/Hub | Vorhandenes `player_profile.gd` ist Statistikgrundlage, kein fertiges Metasystem. Später versionsgebundene Club-/Quest-/Charakterzustände mit stabilen IDs, idempotenten Run-Belohnungen und separatem UI; kein vorweggenommener Umbau im P0. |

P0 zeigt eine direkte und eine vertikale Route, Bremse/Schub/Sprung, Abprallvergleich, Energie und durchgehende Anzeige. Referenzschläge bei 30/60/120 Render-FPS, Landung, Brücke, Hang, Loch, Rücksetzung, Berührungs-/Layouttests; p95 Framezeit und Physikzeit, Speicher soweit verfügbar, Gerätetest auf iPhone 16 und iPad M1. Ziel 60 FPS (16,7 ms Framebudget), keine Behauptung echter Geräteleistung aus CI. Exakte Toleranzen vor Messung festlegen und begründen. Erst persönliche Abnahme entscheidet über die produktive 3D-Architektur.

Die Release-Pipeline `.github/workflows/chain.yml` akzeptiert bislang nur zwei Branches, Testfunktionen/Tag-Namen sind branchabhängig. P0 muss einen begrenzten eigenen Testrelease-Pfad herstellen, Version/Build/Hash und unverändertes Latest prüfen. Keine neue produktive Save-Version oder Entfernung historischer Releases für das Labor.

## Foundation · Regel 7

`Run.start_foundation(ball_id, seed)` startet neue Runs. `start_chain` bleibt der Einstieg für die historischen Regeln und die gemeinsame Initialisierung. Die Simulation behält die 120-Hz-Schrittweite, Sweep und Kraftkurve. `ContentCatalog` hält die Definitionen, `RunPlan` den aktuellen Knoten. Nach erfolgreichem Bahnabschluss oder einer gültigen Wahl schaltet nur Run weiter. Die letzte Bahn kann mit dem letzten Schlag gewonnen werden.

`ChainLoadout.preview` kalkuliert auf einer Kopie. `Run.chain_choice(id, replace_id)` prüft unmittelbar vor der Änderung Angebot, Platz, Preis und Guthaben. `ChainEconomy` verwendet den Seed des Runs und den stabilen Wurfschlüssel des Knotens. `ChainAbilities` verbucht Energie synchron. `ChainEvents` benennt die Felder des schlagbezogenen Protokolls. Audio und die sieben Ansichten in `app/ui/` lesen diese Ergebnisse. Harbor koordiniert Navigation, Lebenszyklus und Spielkommandos.

`user://chain_reaction.v1` behält seinen Pfad. Container 8 speichert Regel 7, Kommandos, Snapshot und Inhaltsrevision 1. Container 5 und 6 behalten ihre vier Felder, ihre alten Kataloge und ihre Regeln. Die Dateien der Hafenrunde bleiben getrennt. Bei einer zukünftigen Regeländerung zuerst Fixtures sichern, eine explizite Migration oder einen separaten Lesepfad ergänzen und die Versionsprüfung anpassen.

`user://profile.v1` übernimmt die UI-Einstellungen und gesehenen Hinweise einmalig. Erst nach dem Speichern des Endzustands verbucht das Profil den Run anhand einer lokalen Zufalls-ID. Nach einem Abbruch zwischen beiden Schreibvorgängen wird die Buchung beim Öffnen des Menüs nachgeholt. Pro Startball zählen Runs und Siege. Münzen sind eingesammelte Bahnerträge, keine Verkaufserlöse. Profil und Replay verändern die Physik nicht.

## Regel 6 · [Gameplay-Rework](GAMEPLAY_REWORK.md)

`Run` protokolliert Start mit Angebotsseed, Schläge mit tickgenauen Aktionen, Auswahl und Golfbag-Kommandos. `Chain` trennt Ressourcen und Zonen beim Laden der Bahn. Die Liste verbrauchter IDs lebt bis zum Bahnwechsel, Energie nur bis zum Schlagende. Kisteninhalte werden erst nach der Zerstörung sichtbar und sammelbar. Je Tick gelten sechs Kollisionsdurchläufe, je Schlag 2400 Ticks als Obergrenze. Landet die Sprungfeder in einer Kiste, kehrt der Ball zur Schlagposition zurück.

`chain_stats.gd` berechnet Werte und Beiträge aus `content/chain.json`. Alle Beiträge werden mit ihrer Stufe multipliziert und addiert. Rundung auf die nächste ganze Zahl, halbe Werte von null weg, dann Begrenzung auf den definierten Bereich. Startenergie wird zusätzlich auf die Kapazität begrenzt. Der Shop rundet den rabattierten Preis ab, mindestens eine Münze. Der Münzbonus sammelt Hundertstel über den Run und zahlt ganze Münzen aus. Verkaufserlöse zählen nicht als Bahngewinn.

`Chain.preview` wertet die geänderte Ausrüstung auf einer Kopie aus. Nach der Bestätigung prüft das Run-Kommando Preis und Zustand erneut. Nur erfolgreiche Änderungen gelangen ins Protokoll. Ein lokaler Zufallsgenerator verwendet Run-Seed + 2 × Bahnindex + Shopindikator. [Glück und Angebote](GDD.md).

Neue Spielstände haben Container und Regel 6. Die Versionsauswahl in `save_repository.gd` hält Container 5 lesbar. Der eingefrorene Code in `chain49.gd` und `chain49.json` spielt die alten Kommandos nach und beendet den laufenden Run unter seinen ursprünglichen Regeln. Der Wechsel zu Regel 6 erfolgt beim nächsten Neustart. Testdatei aus Build 49 in `tests/fixtures/chain49.bin`.

## 0.12.0 · Vergleich

Run.start_trial initialisiert Regel 4 im Container 4. FIRST, HALT, MANEUVER und BUOY sind stabile Phasen mit genau einer Auswahl. prepare speichert Bojenentfernung und Ruderseite. Die Rollaktion wird im Schlagprotokoll am Simulationstick festgehalten. Trial gruppiert Zusatzregeln beim Bahnstart, verarbeitet Geschwindigkeitswechsel und liefert eine Vorschau ohne Ressourcenverbrauch. Die Kontaktprüfung folgt der Segmentregel aus Build 44. Das bisherige shot-Format nutzt beim Replay weiterhin die alte Kontaktprüfung.

## Hafenrunde 0.11.0

Regel 3 entnimmt den Angebotspool der Definitionsreihenfolge von content/builds.json. Beim Anlegen der Ausrüstung gruppiert BuildEffects die Operationen nach Ereignis. Aufwertungen kommen vor passiven Teilen, innerhalb jeder Gruppe gelten stabile ID und Regelreihenfolge. Aus dem Inventar rekonstruierbare Effekte werden nicht separat gespeichert. Vergleich und Spiel verwenden dieselbe Auswertung. Die bestehenden Prämien-IDs verhindern doppelte Buchungen.

Der Dateiname harbor.v3 bleibt für die automatische Übernahme bestehen. Container 3 akzeptiert Regeln 1 und 2 samt einzelnem Bremstick. Container 4 akzeptiert Regel 3 mit höchstens 512 Kommandos und 512 KiB. Das vierte Feld eines Schlags ist eine Liste von [Tick, Fähigkeits-ID]. Bislang ist nur eine Aktion ability.brake erlaubt. Der Vergleichszustand enthält die Katalogversion. Vor inkompatiblen Katalogänderungen eine weitere Regelversion und den zugehörigen historischen Katalog sichern.

## Hafenrunde 0.9.0

harbor.gd übersetzt Eingaben in Kommandos. run.gd koordiniert run_state, route_plan, rewards und inventory. Die deterministischen Ströme für Layout, Aufträge, Angebote und Angriff entstehen einmal aus dem Seed. hole_simulation erweitert den alten Kern um die Geometrie aus content/courses.json. fairway liest dieselben Segmente und Ziele. Die 120-Hz-Simulation läuft nur beim Rollen.

sweep.gd berechnet den frühesten Kontakt entlang der relativen Verschiebung mit Kreis oder Kapsel. Bei Gleichstand gilt Rückkehr an die Platte vor Kugelkontakt vor Spielerplatte vor Segment in Datenreihenfolge. Bis zu sechs Kontakte lösen die Restzeit eines Ticks auf. Die Massen sind 1 und 1,4, die Stoßzahl ist 0,92. Der Normalimpuls ist −1,92 mal relative Normalgeschwindigkeit geteilt durch die Summe der inversen Massen. Die Bremse ändert ausschließlich die eigene Geschwindigkeit.

save_repository.gd speichert ein v3-Kommandoprotokoll samt Plan und Vergleichszustand. Laden rekonstruiert ausschließlich gültige Kommandos und vergleicht das Ergebnis. Während eines Schlags bleibt der letzte stabile Stand erhalten. Eine temporäre Datei ersetzt den Hauptstand nach gesicherter Vorgängerkopie. v1/v2 nutzen weiterhin hole_checkpoint und main.gd. Die Übung hat keinen Speicherpfad.

## Historischer Stand bis 0.5.0

### Messbahn

Godot Standard und typisiertes GDScript. Die Messbahn nutzt eine ebene Simulation mit festem Takt von 120 Hz. Die Projektion in fairway.gd zeichnet Ball und Bahn schräg. Die Kamera verändert keine Kollisionsgeometrie. main.gd verbindet Regler und Aktionstaste mit dem Modell. hole.gd besitzt Position, Geschwindigkeit, Schläge, die gewählte Startausrüstung und die Bremsladung. Die typisierten Godot-Ressourcen in content/equipment/ enthalten die Kennung, den Anzeigenamen, die Ballfarbe und die Faktoren für Bande und Bremse. Die Auswahl gilt ab dem ersten Schlag bis zum Neustart. marker.gd verwaltet die versionsübergreifende Testmarke. Weder Shop noch Boss sind Bestandteil dieser Probe.

## Nächste Modulgrenzen

| Verantwortlicher Bereich | Eingabe → Ergebnis | Grenze |
|---|---|---|
| Eingabe und Kamera | Touch/Fokus/Maus/Pad → Richtung, Kraft, Bestätigen, Bremsen | Erst bei Bestätigung wird ein Schlag verbraucht. Projektion und Umkehrabbildung paarweise testen. |
| Bahnphysik | Weltkoordinaten + Zeitschritt → Kontakt, Ruhe, Loch | Einheiten dokumentieren, Grenzwerte per Seed/Toleranz testen. Gleiche Bankwinkel auf Windows und iOS messen. Bei dünnen Hindernissen Sweep gegen Segment oder Kreis. |
| Route und Run | Bahnresultat + Run-Seed → nächste Ziele und Budget | Zwei Folgeebenen vorausplanen. Zufallsströme für Route und Beute trennen. Die Kamera konsumiert keine Zufallszahlen. |
| Inventar, Fähigkeiten, Effekte | IDs + Ereignis → typisierte Änderungen | Nur registrierte Operationen. Einmalige Prämien anhand Ereignis-ID verbuchen. Inventar, Shop und Herausforderungen teilen eine Buchungsfunktion. |
| Gegner und Boss | Gefahrenzustand → sichtbare Telegraphie und Kollisionsziele | Verhalten erst nach Freigabe des spielerischen Modells. Bossziel vor Prämien und Niederlage auswerten. |
| Fortschritt und Saves | Version, Seed, Content-IDs, Runzustand → Snapshot | Versionsnummer, atomarer Ersatz, alte Version migrieren; fehlende IDs über explizite Migration behandeln. |
| Präsentation | Zustand/Ereignisse → Bild, Ton, HUD | Eigene lokale Effekte dürfen Regeln nicht ändern. UI-Fokus, Safe Area und Kontrast real testen. |

Neue Verzeichnisse entstehen mit dem ersten getesteten Anwendungsfall. Seiteneffektfreie Regeln stehen vor Editorwerkzeugen. Profilieren, bevor native Erweiterungen oder eigener Renderer erwogen werden.

## Chain Reaction

Run koordiniert Regel 5. Der gekapselte Speicher user://chain_reaction.v1 verwendet Container 5 und akzeptiert nur die Startwahl, bis zu acht shot2-Kommandos mit tickgenauen Aktionen und vier Entscheidungen. Alte Container bleiben getrennt. Nur stabile Übergänge werden geschrieben. Sandbox-Runden sind ausgeschlossen. HoleSimulation fragt dieselben Sweep-Flächen wie die Vorschau ab und überspringt entfernte IDs. Chain verwaltet Schlag- und Bahndaten, BuildEffects übersetzt die registrierten Regeln. [Details](MILESTONE_CHAIN_REACTION.md).
