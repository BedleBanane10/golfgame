# Hafengrün · Spielentwurf

## Übergeordnete Zielvision (16.12.2026)

[Abgenommene Designrichtung](DESIGN_DIRECTION.md): taktisches Golf-Roguelite, humorvolles Story-Adventure, sichtbarer Wiederaufbau eines Küstengolfclubs, mehrere Charaktere und permanente Freischaltungen. Die Club→Run→Rückkehr→Ausbau-Schleife wird zunächst in einem kleinen Vertical Slice geprüft. Eigenständige Welt, maritimer 2.5D-Hybridstil. Echte 3D-Physik ist ein isoliertes Experiment vor einer möglichen Migration; bis zur Abnahme bleiben die vorhandenen Regeln erhalten. Story, Figurenfähigkeiten und Wirtschaft noch nicht final. [Aktuelle Roadmap](ROADMAP.md).

## Verbindliches Ziel für Chain Reaction

[Einfache Regeln, verständliche Gegenstände, komplexe Spielmöglichkeiten](GAMEPLAY_REWORK.md). Die buildabhängige Aufladung und verschachtelte Itembedingungen aus [Build 49](MILESTONE_CHAIN_REACTION.md) sind überholt. Die Hafenrunde bleibt getrennt.

Jeder Ball startet pro Schlag mit 2 von 6 Energiepunkten. Jede Kugel bringt grundsätzlich 1 Punkt und verschwindet für diese Bahn. Restenergie verfällt. Münzen bleiben getrennt. Aktive Fähigkeiten kosten Energie. Das Golfbag erklärt wirksame Werte und zeigt Änderungen vor der Bestätigung. Passive Kombinationen bleiben frei.

**Spielprobe** · Gegenüber Build 49 sollen Spieler nach einem Versuch die Aufladung erklären und auf derselben Bahn je nach Ausrüstung bewusst zwischen direkter Linie und Ressourcenweg wählen können.

### Regel 7 ab Build 51

Ein Ball, bis zu drei aktive Fähigkeiten und unbegrenzt viele passive Items. Bei einer vierten Fähigkeit zeigt die Auswahl den Verlust einschließlich Stufe. Bestätigung ersetzt den gewählten Platz ohne Verkaufserlös und bezahlt gegebenenfalls den Kauf. Abbrechen bewahrt das Angebot, Ablehnen überspringt den Fund. Der Verkauf einer Fähigkeit am Kai gibt den Platz frei. Es gibt keine passive Reserve für aktive Fähigkeiten. Die Controller-Taste gehört weiterhin zur Fähigkeit. Die Hypothese ist, dass drei sichtbare Aktionen die Wahl während des Rollens erleichtern. Vergleich mit Build 50 und Abnahme siehe [Prüfstand](releases/0.17.0.md).

### Historische Spielregeln in Build 50

Volle Kapazität lässt die nächste Energiekugel liegen. Münzen und Kugeln zählen ab dem konfigurierten Sammelradius. Die aktive Magnetfähigkeit sammelt einmalig mit zusätzlicher Reichweite. Die freie Wahl von Ball, aktiven und passiven Gegenständen bleibt bestehen. Sechs aktive Fähigkeiten passen im Layouttest gleichzeitig in die Sandbox. Eine feste Grenze von drei bringt derzeit keinen belegten Vorteil.

Nach den ersten beiden Bahnen folgen jeweils ein freier Fund und der Kai-Shop. Ein Kauf oder „Weiter“ bringt dich auf die nächste Bahn. Verkaufen und Aufwerten geht vorher im Golfbag. Ein Einkauf kostet grundsätzlich 10 Münzen, eine Aufwertung 5. Ein Verkauf bringt 3. Das Loch zahlt 7. Ein Umweg kann den Kauf ermöglichen.

**Glück.** Für jede neue Fund- und Shopauswahl erhält der erste passive Platz eine Chance von min(100, 15 + 5 × Glück) Prozent auf ein seltenes Item. Bei 3 Glück steigt sie von 15 auf 30 Prozent. Ein gleichverteilter Wurf von 1 bis 100 muss höchstens diesen Wert erreichen. Ohne verfügbaren seltenen Gegenstand rückt ein gewöhnlicher nach. Bis zu drei weitere gewöhnliche Gegenstände folgen ohne Wiederholung. Bereits erzeugte Angebote bleiben unverändert. Glück beeinflusst keine Physik, Münzen oder Bahnen.

## Spielbare Regeln 0.12.0

[Build-Test mit Seed 17](releases/0.12.0.md) und Klassikrunde übernehmen direkte Züge, eingeblendete Kraft und ausrüstungsabhängige Abprallvorschau aus [Build 44](KRAFT.md). Nur der Build-Test bietet Lotsenball, frühe Funde und die Auswahl der Rolltaste und Zielboje am ersten Halt.

## Spielbare Regeln 0.11.0

Die Regeln von [Build 42](MILESTONE_010.md) bleiben für die kurze Hafenrunde maßgeblich. Die Bremse behält 27 % Tempo und ist genau einmal je Bahn verfügbar. Die vorhandene Aktionstaste bleibt die einzige Rolltaste. Weitere Fähigkeiten sollen vor der Schlagfreigabe vorbereitet werden. Die große Hafenrunde mit acht Bahnen ist geplant.

## Spielbare Regeln 0.9.0

Hafengrün lässt die Wahl zwischen direktem Loch und Auftragsprämie. Der Planungshalt verändert die nächste Geometrie. Am Kai entscheidet das Loch über Kaufkontrolle im Shop oder kostenlosen Fund aus der Truhe. Die Werft belohnt eine vorbereitete Mehrfachbande, die Lagune einen gezielten Stopp vor dem Winkelwechsel. Nach dem gemeinsamen Fund verlangt die Schleuse einen Rückstoß gegen die Platte oder einen eigenen Bandentreffer, dann einen separaten Putt.

Korkkern verkürzt den freien Auslauf, Messingrand verlängert die Bandenlinie. Fangnetz erlaubt eine schnellere Annäherung, der Kompass hilft beim Planen eines indirekten Schlags. Die Hafenkasse erhöht den Wert eines Auftrags, der Ring sichert einen riskanten Versuch. Der Handschuh bindet die Entscheidung, wann zu bremsen ist. Der Abprall-Ball erlaubt bei gleichem Startwinkel andere Ziele. [Vergleich und Werte](BALANCING.md).

## Was der Spieler tut

Am Abschlag sind zwei Wege zu sehen. Zum Shop führt eine enge Bande. Die Truhe liegt auf der breiteren Linie. Mit Münzen und einem Abprall-Ball lohnt sich der Versuch zum Shop. Der Ball verfehlt den Ausgang und bleibt auf einer Auffangfläche liegen. Für einen weiteren Schlag kann der Spieler das Ziel erneut anspielen oder von seiner neuen Lage zur Truhe abbiegen. Sobald der Ball fällt, steht die Route fest.

Diese Szene ist der Maßstab für die Produktion. Die folgenden Regeln beschreiben den **Zielentwurf**. Für den tatsächlich laufenden Umfang gelten der geprüfte Build, sein Changelog und das Testprotokoll. Die Versionsbezeichnung 0.1 des historischen Entwurfs bezeichnet einen geplanten Mini-Run. Die erste Installationsprobe des Neustarts hat eine eigene Versionsfolge.

## Spielregeln und Herkunft

Die Entscheidungen stammen aus dem historischen Hauptdokument, den sieben Designkapiteln, dem bisherigen GitHub-Stand und dem Neustartauftrag. Bei Widersprüchen gilt die jüngste Entscheidung des Projektinhabers. Simulator und Windows dienen während der kostenlosen Entwicklung als Prüfumgebungen. Signierung und TestFlight stehen nach inhaltlicher Fertigstellung zur Entscheidung. Geräteleistung, Touchgefühl und reale Installation bleiben bis zum physischen Test offen.

| Bereich | Bestätigte Regel | Konsequenz für die Abnahme |
|---|---|---|
| Abschlag | Direkt am ersten Tee die für diesen Run bindende Grundausrüstung wählen. Richtung und Kraft bleiben bis zur separaten Bestätigung korrigierbar. Kurze Ziellinie, leicht schräge, vor dem Abschlag drehbare Kamera. | Loslassen verbraucht keinen Schlag. Zwei Bestätigungen im selben Rollvorgang ergeben einen Abschlag. Kamera bleibt beim Rollen stabil. |
| Ausrüstung | Abprall-Ball erhält an der Bande mehr Tempo. Der Bremshandschuh bremst stark in Laufrichtung, genau einmal pro Bahn. | Mehrere Schläge auf der Bahn füllen die Ladung nicht auf. Beide Builds sollen eine andere Linie begünstigen. |
| Route | Karte zeigt zwei **kommende** Ebenen und Verbindungen. Getroffenes Loch bindet sofort. Beim Shop erscheint das Shop-Symbol, das Sortiment erfährt man vor Ort. | Auch ein unerwartet getroffenes Loch führt in den zugehörigen Raum. Der Kartenausschnitt begrenzt nicht die Gesamtlänge eines Runs. |
| Schlagvorrat | Gemeinsamer Vorrat für den Run. Ein Schlag wird bei seiner Freigabe verbraucht. Gute Schläge können Schläge zurückbringen. | Letzten Schlag zu Ende simulieren. Zuerst finales Bossziel prüfen. Andernfalls verdiente Prämien inklusive Lochbelohnung verbuchen, dann Niederlage bei weiterhin null Schlägen prüfen. |
| Auftrag | Vor dem Schlag wählbarer Auftrag mit fest zugeordneter, sichtbarer Prämie. Münzen bestätigt, zusätzliche Schläge als Prämienoption. | Auf der Testbahn zählt der Stillstand in der markierten Zone. Durchrollen allein erfüllt den Auftrag nicht. Derselbe Abschluss darf bei Laden oder mehrfachen Ereignissen nicht doppelt auszahlen. |
| Nutzung der Funde | Normale Truhen bieten eine Auswahl. Shop erlaubt mehrere Käufe, solange das Guthaben reicht. Umbau im Shop oder an festen Planungshalten. Eine Aufwertung des Zusatzteils im Shop bleibt nach Demontage erhalten. | Ausrüstung bleibt während einer Bahn gesetzt. Vor dem Boss gibt es einen Fund mit Nutzen für beide Start-Builds. Verkaufspreis und Rückkauf sind offen. |
| Meta | Golfbag wächst dauerhaft. Neue Funde und spürbare Startvorteile lassen sich freischalten. Ein wechselbares Startteil pro Run. | Ein frischer Spielstand bleibt spielbar. Bereits freigeschaltete Teile sind nach Update verfügbar. Konkrete Freischaltbedingungen sind offen. |
| Boss und Stil | Mini-Run endet mit einem Boss. Rüstungsziele und Zurückspielen gegnerischer Kugeln sind bevorzugte Richtungen. Ausrüstungswechsel sollen an Ball oder Figur erkennbar sein. | Ein grundlegender Bossentwurf geht vor Serienproduktion zur Freigabe. Erst Lesbarkeit von Ball und Treffer prüfen, dann Figurenstil, Dekor und Audio verfeinern. |

## Kleinster zusammenhängender Run

1. **Einstieg.** Am ersten Tee zwischen Tempoerhalt und Bremse wählen. Auf derselben Bahn vergleicht man beide Möglichkeiten. Hier ist ein freiwilliger Auftrag vorgesehen.
2. **Planungshalt.** Zwei Folgeebenen zeigen. Als handgebaute Testvariante kann eine Zusatzbande an einem festen Platz fehlen, steil oder flach stehen. Die Einstellung gilt für die ganze nächste Bahn. Vor dem ersten Versuch den erwarteten Weg nennen.
3. **Gabelung.** Eine präzise Direktlinie erreicht den Shop. Eine geänderte Bande eröffnet eine weitere Linie. Die Auffangfläche lässt nach einem Fehlschlag mindestens eine sinnvolle Wahl. Shop und Truhe führen zu unterschiedlichen unmittelbaren Belohnungen.
4. **Boss.** Beide Routen führen in denselben Abschlussraum. Entwurf zur Erprobung: Die letzte Rüstungsplatte lässt sich entweder über Bande oder mit einer zurückgespielten Kugel brechen. Das Verhalten des Bosses ist vor dem Schlag sichtbar. Siegergebnis, Niederlage und Neustart müssen sich reproduzieren lassen.

## Abweichende Prototypen und offene Entscheidungen

| Befund | Behandlung |
|---|---|
| Das Unity-Hauptprojekt enthält die erste Bahn sowie beide Startausrüstungen. Die Landezone ist im historischen GDD spezifiziert. | Keine Umsetzung der Zone allein aus dem GDD ableiten. Die alten Abnahmeschläge eignen sich als Regressionstests, sobald Geometrie und Einheiten feststehen. |
| Der separate Unity-Prototyp Tidebreak verwendet einen Vier-Schlag-Vorrat, Abschlag beim Loslassen und eine Bremse pro Schlag. | Als Vergleich für Gesten, Projektion und Rollgefühl verwenden. Diese Varianten ändern die bestätigte Standardsteuerung und Laderegel nur nach Entscheidung. |
| Historisch wurden PC-first, Unity und SideStore festgelegt. Der Neustart hat die technischen Entscheidungen geöffnet und Apple-Ausgaben verschoben. | Native gemeinsame Codebasis. Den iOS-Installationsstatus stets getrennt von der Spiel- und Simulatorreife führen. |
| Abzug erst nach Überschreiten von Par wurde für die erste Fassung verworfen. Idle-Fortschritt, Streuradius, freies Platzieren, Clubhaus und Verkauf haben keine aktuelle Freigabe. | Keine Abhängigkeit des Mini-Runs von diesen Ideen. Vorschläge erst mit konkretem Problem, Gegenprobe und geschätztem Aufwand einreichen. |
| Zwei Trefferwege am Boss, genau zwei Truhenangebote, Zahl der Aufträge, fünf Startschläge und Werte für Reibung und Bremsstärke sind Testentwürfe. | Datenversion pro Versuch festhalten. Änderungen an der zentralen Regel zuerst vorlegen. |

Der visuelle Entwurf verwendet in der Stilprobe eigene Formen, Farbflächen, Animationen und Klänge. Die Referenz *Dave the Diver* beschreibt Wärme und Charme. Ein Motiv wie ein Hafen bleibt ein Vorschlag. Detailumfang und Art Direction werden anhand der Silhouette bei tatsächlicher Spielgröße entschieden.
