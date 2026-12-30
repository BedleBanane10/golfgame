# HAFENGRÜN — Art Bible v1.1
**Stand 30.12.2026 · Art Direction · Gezeitenbucht und Spielwelt**

Version 1.1 ergänzt das Briefing des Game Designs vom 30.12.2026. Das ursprüngliche Art-Direction-Paket v1.0 bleibt als historische Asset-Quelle unverändert. B69 ist freigegeben; B70 ist ein Grafiktest. Diese Bible definiert die Zielrichtung kommender visueller Tests, nicht bereits ausgelieferte Funktionen.

## 1 · Gestaltungskern
Hafengrün ist ein humorvolles Golf-Adventure an einer eigenartigen Küste. Die Welt ist einladend, lebendig und manchmal kurios: ein Golfball, der ein rostiges Krustentier besiegt, ist genauso wichtig wie ein schöner Sonnenuntergang. Das Spielgefühl soll zwischen gemütlichem Küstenabenteuer, physikalischer Präzision und überraschend eskalierenden Builds liegen. Dave the Diver ist Referenz für Stimmung, Humor und den Kontrast zwischen Abenteuer und Alltag, nicht für konkrete Figuren, Karten, Musik oder Assets.

**Abgenommen:** 2.5D-Hybrid; echte räumliche Umgebung mit stilisierter, mittelstarker Pixeloptik; Golfclub als Strandbar mit Golfidentität; lustige eigenständige Charaktere; Energieanzeige durchgehend; sichtbare Höhen/Tiefen und perspektivische Entwicklung; die einzige direkt gesteuerte Figur in Expeditionen ist der Golfball. Im Club freie Charakterbewegung.
**Zusätzlich festgelegt (v1.1):** zusammenhängende mittelgroße Gezeitenbucht, Wechsel offener und dichter Abschnitte, ballgebundene automatische Entdeckungskamera mit festem Winkel und erweitertem Blick beim Zielen, natürliche Sichtbarrieren, separate sich vervollständigende Gebietskarte, lebendige Küste, unterschiedliche kreative Verhaltensweisen, Entdeckungs- und Clubidentität. Die ruhige und humorvolle Stimmung trägt ein unterschwelliges Geheimnis.
**Zur Abnahme:** genaue Palette, konkrete Bildentwürfe, Gebietsdichte und Kameraparameter, Modulmaße, Kreaturen-Einzeldesigns und technische Budgets. Keine finale Weltgeometrie und keine Freigabe der neuen Gameplay-Regeln durch Art Direction.

## 2 · Bildsprache
- Stilisiertes 3D mit handgesetzten Pixelclustern in Texturen. Mittlere Pixelgröße: deutlich ablesbare Cluster bei Nahsicht, aber keine groben Minecraft-artigen Blöcke. Klare Silhouetten, gezielte Kantenakzente, sanftes gerichtetes Licht. Keine Fototexturen, kein übertriebener Bloom, kein vollbildlicher Pixel-Filter.
- Landschaft aus hellem, warmem Sand, saftigem Gras, ungleichmäßigen steinernen Küstenkanten, Holzstegen, Türkiswasser; Vegetation windbewegt in kleinen Gruppen. Maritime Details wie Fischernetze, Bojen, Tau, Treibholz und Muscheln.
- Leitmotiv wiederverwendeter Hafenmaterialien. Der alte Club wirkt selbst gebaut, gastfreundlich und ein wenig marode; Ausbau macht ihn sichtbar lebendiger. Kein Luxus-Resort.
- Spielflächen haben zurückhaltendere Texturen als Dekoration. Die Farbigkeit bleibt lebendig; Ball, Schlagziel und Gefahren müssen immer den höchsten lokalen Kontrast haben.
- Pixelartige 2D-Charaktere/Porträts im Club, eigene Silhouetten und komische Animationen. Renzo bleibt Arbeitsname für eine fiktive Figur mit dunklem zurückgebundenem Haar, Brille, Bart und eigener Persönlichkeit, als subtile Anspielung statt Porträtkopie; noch nicht Teil von B69–70.
- Humor in Bewegungen, Gestik und Details, nicht durch permanentes visuelles Chaos.

### Palette (Startwerte; in Engine prüfen)
| Rolle | Farbe |
|---|---|
| Wasser tief / UI-Hintergrund | #073B46 |
| Wasser heller / Energie | #4CE8E3 |
| UI-Text und Schaum | #FFF0CF |
| Ausdauer / Messing | #E9B44D |
| Gefahr / feindliche Warnung | #F16A53 |
| Gras | #6DA358 |
| Sand | #E7C68E |
| Fels | #887A69 |
| Holz | #B9824E |

Farbe ist nie einziger Informationsträger: Energie erhält Blitz, Ausdauer eine eigene Zeile/Meter, schwacher Punkt Kerben/Glanz, Warnung Ring + Geste.

## 3 · Gezeitenbucht als zusammenhängende Region
Gezeitenbucht wird die erste mittelgroße, vollständige Küstenregion, nicht eine Folge sichtbarer Minigolfbahnen. Die Landschaft wird aus kompatiblen Modulen aufgebaut, die als natürliche Umgebung gelesen werden. Das Originalbild 01_Gezeitenbucht_Gameplay.png im v1.0-Paket bleibt Stilreferenz; die neuen Konzepte präzisieren die regionale Struktur. Jede Anordnung ist eine illustrative Visualisierung, weder finaler Seed noch bindendes Level-Layout.

**Ist-Stand B70:** wie in [BUILD70.md](../BUILD70.md) dokumentiert, erste 3D-Darstellung auf Grundlage B69 mit Blick auf das gesamte Feld, vorhandener planarer Gefällefläche, ohne begehbare Unterbrücke; Icons und WAVs aus dem v1.0-Paket. Persönlicher Grafik-, Hör- und Gerätetest offen. Die nachfolgenden Entdeckungskamera-/Höhenideen sind Zielkonzepte; sie benötigen ein separates, gemeinsam abgestimmtes Graybox-/Kameratestvorhaben vor größerer Asset-Produktion.

### 3.1 · Landschaftsfamilien und räumlicher Rhythmus
| Familie | Formen, Materialien und visuelle Aufgabe |
|---|---|
| Küstenwiesen und Sandbänke | Breite ruhige, helle Flächen als Orientierung und Platz zum Planen von Schlägen; unregelmäßige Grassäume, weiche natürliche Übergänge. |
| Holzstege und Hafen | Schmale, kantige, belebte Abschnitte aus alten Brettern, Taue/Pfähle an Rändern, kleine Schuppen als natürliche Sichtbarriere. |
| Klippen und Plattformen | Klar lesbare Felsstufen, breite Terrassen, nachvollziehbares Höhenprofil und sichtbare Zugangskanten. |
| Gezeitentümpel und Grotten | Niedrig liegende feuchte Flächen, dunklere kühle Felseingänge, Schaum und Reflexe als Materialhinweis; Ausgänge nur dort, wo der Spielzustand sie erlaubt. |
| Unterführungen/Brücken | Zwei verständlich getrennte Höhenebenen und nachvollziehbarer freier Raum; kein vorgetäuschter Durchgang. |
| Landmarken | Leuchtturm, Boje und charakteristische Hafenobjekte als lokale Anker, nicht als globale Marker über verborgenen Bereichen. |

**Räumlicher Rhythmus:** offener Einstieg → dichterer Hafen-/Felsabschnitt mit Entscheidungen → erneut einsehbare Fläche oder Terrasse → möglicher geschützter Seitenraum. Wechsel und Reihenfolge sind Beispiele, kein fester Rundkurs. Offene Bereiche erlauben planbare Flugbahnen; dichte Bereiche fördern kurze Schläge und Neugier, ohne permanente Engpässe. Wegbreiten, Distanzen und vertikale Geometrie erst nach Simulation und Blicktests bestimmen. Keine numerischen Sollgrößen ohne Game Design/Projektmanagement.

### 3.2 · Orientierung und Gelände

- Wiederkehrende Orientierung: Leuchtturm am Hauptziel, klar unterscheidbare Boje am Nebenausgang, markanter Steg auf einer Route; Landmarken bleiben lesbar trotz variabler Küste.
- Terrain: Gras, Sand, Fels, Wasser, Rampen, Kanten, Holz. Optische Höhen entsprechen simulierten Höhen und begehbare Bereiche entsprechen Kollisionsdaten. Kein dekorativer Eindruck eines erreichbaren Weges in gesperrtes Terrain.
- Kamera: verbindliche Designrichtung ist die ballgebundene automatische Entdeckungskamera (siehe §3.3); keine globale Rundumsicht als dauerhaftes Spielziel und keine frei verschiebbare Kamera. B70 ist noch eine Vollfeldansicht.
- Ball weiß/creme, gezielte dunkle Kontur und kleiner Kontaktfleck am tatsächlichen Boden. Ballhöhe ist anhand Schatten, Trennung und Flugbahn erkennbar. Schatten darf nicht mit Zielhilfe konkurrieren. Ein Ballbildschirm-Durchmesser als Test 12–20 px bei typischer Mobilansicht (skalieren, prüfen).
- Zielhilfe: Linie nur während des Zielens abhängig vom aktuellen System, klarer Kraftindikator; nicht permanent anzeigen. Der Ball darf vollständig ausrollen. Das Loch erhält eine echte dunkle Vertiefung, klaren Rand und Landmarke; Boje (Nebenausgang) vs Leuchtturm (Hauptziel) nicht verwechseln.
- Wasser: ruhige, kleine Schaumcluster, scrollende Wellen gliedern Küste. Strömung, dynamische Gefahren und Interaktion nur auf Grundlage tatsächlicher Simulationsdaten visualisieren (siehe §4.2). Animierte Welle pro Material/Instanzen, keine Einzelpartikel-Flut.
- Licht: warmes Hauptlicht von einer Seite; kühler weicher Fill, konsistente Schattenrichtung; zunächst eine Tageslichtstimmung. Feine kontaktnahe Schatten zuerst, AO/weitere Effekte erst nach Profiling.
- Technischer Anschluss: die Expedition in B68 nutzt eine autoritative planare Simulation mit z/vz, Höhen/Wänden/Rampen. Nicht durch neue RigidBody-Physik ersetzen! Visuelle 3D-Adapter lesen die aktuellen Welt-/Höhen-/Objektkoordinaten. 3D-Modelle nie zur zweiten Quelle der Kollisionsregeln machen. Das existierende 3D-Lab ist nur eine technische Referenz.

### 3.3 · Entdeckungskamera, Zielmodus und Sicht
- Standard: feste schräge orthografische bzw. orthografisch wirkende Sicht, sanftes ballgebundenes Following (35–45° Neigung als bisherige Testspanne, nicht als finaler Winkel). Sichtzentrum folgt der tatsächlichen Ballposition; Flug kann visuell verfolgt werden, ohne dass der Spieler die Karte frei erkunden kann. Keine ungewollte Rotation, kein freies Panning.
- Zielen: leicht erweiterter Sichtbereich (erster Vergleichsvorschlag +10–20 % sichtbare Weltbreite). Sanfter Übergang ohne Sprung; Ball und relevante Landefläche müssen lesbar bleiben. Rückkehr zum normalen Blickbereich beim bestätigten Schlag, ohne Eingaben oder Steuerung zu ändern. Parameter anhand gleicher Seed-/Schlagtests abstimmen, keine feste Freigabe vor Gerätetest.
- Natürliche Verdeckung: Felsen, Gebäude und Geländeformen verdecken entfernte Bereiche, damit Geheimnisse nicht vorzeitig sichtbar sind. Keine Röntgensicht durch die ganze Region. Lokale Transparenz nur an aktuell überdeckenden Teilen im unmittelbaren Verlauf von Ball, Landekontakt und entscheidender Zielhilfe; andere Felsen/Objekte bleiben undurchsichtig. Wiedereinblenden nach Ende der Überdeckung; keine globale Materialänderung.
- Sicht und Physik bleiben getrennt: eine überdeckte, aber tatsächlich begehbare Fläche ist lesbar; eine schmale Kante oder gesperrter Weg darf nicht als Abkürzung suggeriert werden. Kein Aufdecken durch HUD-Marker oder Kamera-Zoom über bereits entdeckte/legitime Information hinaus.
- Flugbahn: nachvollziehbare Ballhöhe, Bodenschatten, Tiefenstaffelung; VFX/Zielhilfe dürfen keine verborgene Geometrie oder Kreaturen verraten. Ob und wann Zielhilfe an unbekannten Hindernissen endet entscheidet Game Design/Management.
- Testfälle: offene Wiese, dichter Hafen, kurzer Rampen-/Terrassenwechsel, Überdeckung eines Balles, Abbiegen hinter Fels, Ziele/Notausgang, dieselben Fälle auf iPhone Touch und iPad Controller. Kein Versteck versehentlich sichtbar; keine falschen Blockaden, kein Zitter-/Zoomgefühl.

## 4 · Modulregeln und Wanderflut
Das Modulbild 03_Module.png zeigt 12 visuelle Familien, keine importierbaren Meshes. IDs und Produktionsprioritäten stehen in Asset_Manifest.csv.
- Jedes Modul hat stabile Asset-ID, Footprint in Weltkoordinaten, dokumentierten Pivot, Nordrichtung, erlaubte Rotationen, Ein-/Ausgangssockel, Höhenprofil und Tags. Der Generator wählt die Daten; Renderer ordnet Assets zu. Verbindungen nur zwischen kompatiblen Höhen, Breiten und Terrain-Tags. [Der B69-Modulvertrag](../BUILD69.md#koordinaten-und-nähte) definiert gespeicherten Pivot oben links, Modellursprung unten mittig, Abbildung (x,z,y) und erlaubte Rotation 0°. Gegenwärtige Bodenstreifen haben gemeinsame Grundhöhe 0; das Gefälle ist zunächst eine Beschleunigungsfläche. Künftige echte Höhen- und Socketwechsel zuerst technisch abstimmen, nicht aus den Bildern ableiten.
- Grundtypen: begehbares Gras/Sand; flache und erhöhte Kante (gerade/innere/äußere Ecke); Rampe auf kompatible Höhe; Wasser-/Uferübergang; Steg/Brücke und passende Anschlussstücke; Fels/Wand; Landmarken. Module über sichere Referenzflächen verbinden, Übergänge systematisch testen.
- Dekoration: Seed-deterministische Wahl aus separaten Varianten, nie im Schlagpfad, vor Pickup/Loch oder an Entscheidungspunkten. Dekor ohne Kollision kennzeichnen. Wiederverwendung mit Rotation und Farbvarianten, sofern keine spielerisch gerichteten Merkmale.
- Feste Landmarks und Ziel-/Ausgangsmarker von dekorativen Modulen unterscheiden. Art-Seed nicht mit Gameplay-RNG koppeln.
- Prüfungen: kein Loch/Überstand an Naht, keine falschen Höhen, keine abgeschnittenen Schatten, keine ungewollten Kollisionsflächen, Unterbrücke verdeckt Ball nie, alle Ziele lesbar.

### 4.1 · Natürliche Modulübergänge und Höhen
- Keine sichtbaren rechteckigen Raster-/Tilegrenzen: Terrainmaterialien, Grasfransen, Felsstrata und Uferschäume greifen optisch ineinander; Art-Varianten, Kantenblends und Eck-/Anschlussvarianten lassen sich getrennt von Kollisionsdaten kombinieren.
- Breite, Kurven und leichte Asymmetrie aus dem verbindlichen Simulations-Footprint ableiten. Keine Deko erzeugt neue tatsächliche Begehbarkeit, Hindernisse oder Kollisionsflächen. Gleiche Bodenhöhe → ebener Übergang; unterschiedliche autoritative Höhen → erkennbare Rampe/Stufen/Drop entsprechend erlaubter Ballphysik; unter/über → nur mit einem expliziten Unterfahr-/Mehrhöhenvertrag. Kein nur optischer Höhenwechsel im spielbaren Bereich.
- Landschaftsmodule gruppieren sich zu wiederkehrenden Landschaftsfamilien, mit variierender dichter/offener Umgebung und Ankerobjekten. Natürliche Komposition bleibt bei unterschiedlich generierten Passagen erkennbar, ohne dass jede Kombination gleich aussieht.
- Priorität: ein exemplarischer zusammenhängender Abschnitt mit Wiese/Sand/Steg/Fels, offenem und dichtem Bereich, Höhen- und Sichttest vor finaler Textur-/Meshfamilienproduktion. Zunächst Graybox-Daten und Artvarianten, keine Massenproduktion.

### 4.2 · Lebendige Umgebung und Wanderflut
| Phänomen | Visuelle Sprache | Grenze |
|---|---|---|
| Strömung | Gerichteter Schaum, Driftpartikel, fließende Wasseroberfläche | Richtung/Stärke nur aus autoritativem Zustand, Dekor nicht als Strömung verkaufen. |
| Wind | Gräser, Flaggen und Taue in gemeinsamer Richtung; Böen kurz stärker | Nur spielrelevanten Wind als solchen anzeigen; dekorative Bewegung anders dosieren. |
| Vegetation | Kleine Gruppen mit versetzter Bewegung, ruhige Rollfläche | Keine künstlichen Hindernisse oder Sichtversprechen. |
| Dynamische Gefahren | Erkennbarer Vorlauf, Silhouette, Bewegungsrichtung und kurzer Abschlussimpuls | Warnung vor Wirksamkeit; Timing und Reichweite aus Simulation. |
| Interaktive Objekte | Material/Griff/Bewegung zeigen klar mögliche Interaktion, Zustandswechsel mit kurzem Effekt | Keine fiktiven Interaktionen oder neuen Spielmechaniken allein durch Art. |
| Wanderflut | Ungewöhnlich veränderte Sandlinien, versetzte Treibstücke, feine wiederkehrende Zeichen/Muster | Verlässliche Landmarken, subtile Rätselstimmung; nicht als Countdown darstellen. |

Die Bewegungsintensität ist untergeordnet zur Flugbahn, den Kreaturen und Fähigkeiten. Sound dient Material, Nähe und Ereignis; keine dauerhaften lauten Loops.

## 5 · Schrottkrabbe (scrap_crab.v1)
Bild 02_Schrottkrabbe.png: runde rostfarbene Krabbe mit zusammengeschraubtem Hafen-Schrott, Seilwinde als Panzer, Algen und einer schiefen Kurbel. Große expressive Augen; grimmig, aber niedlich. Gelbe Messingplatte mit eingekerbter Schwachstellenform auf ihrer weltlinken Seite. Das ist ein physisches Erkennungsmerkmal; Sprite nie unkontrolliert spiegeln. 
B68-Basis: HP 5, Radius 3, Höhe 2.4, Warnung 42 Ticks, Reichweite 9, Stoß 14 (sind Implementierungswerte des Prototyps, keine Art-Balance-Vorgaben). Trefferstärke und Drop aus autoritativer Logik. Messing in der Bucht, Kupfer in der zweiten Zone.

| Zustand | Bild / Bewegung | Technische Bindung |
|---|---|---|
| Idle | Atembewegung, Zangenwippen, Kurbel zittert | 4–6 Frames oder einfache Bones, Loop |
| Patrouille | seitliches Krabbeln, Seilbewegung | 6–8 Frames, Richtung ohne Weakpoint-Spiegelung |
| Windup | Körper tief, große Zange hoch, rot-oranger gestrichelter Radius am Boden, Pfeil/Orientierung | tatsächlicher Warnzeitraum; kein künstliches Delay |
| Push | kurzer Vorstoß der Zange, Staub-/Schrottring | echtes Push-Event und Reichweite |
| Normaler Treffer | kurzer weißer Funke, Metallzucken, Zahl | shell_hit.v1, tatsächliche Schadenszahl |
| Schwachstelle / starker Treffer | goldener kantiger Stern, sichtbare Platte, stärkerer Impuls | Schadens-/Weakpoint-Flags nutzen, nicht visuell erraten |
| Besiegt | zusammensacken, lockere Schrauben, kleine Staubwolke | defeat / drop, Ressource separat sichtbar |

HP-Leiste oberhalb der Silhouette, maximal 5 Segmente für aktuelle HP. Keine permanente HP-Leiste für unbeteiligte Gegner, sofern Design/Lesbarkeit im Test passt; im Kampf sichtbar. Animationszeiten niemals Gameplay überschreiben. Konzeptblatt ist KEIN Sprite-Sheet: Frames später auf konsistentem Raster, Pivot und Winkel exportieren.

### 5.1 · Kreaturenfamilien (weitere Arten sind Vorschläge)
Kreaturen sind Teil eines Ökosystems, keine uniforme Gegnerliste. Form, Bewegung und Effekte machen Verhalten, ungefähre Gefährlichkeit und physikalische Eigenschaften verständlich. Diese Vorschläge sind keine finalen Designs, Statistiken, Spawnregeln oder Mechanikfreigaben.

| Kreatur | Visuelle Hypothese | Verhaltenslesbarkeit |
|---|---|---|
| Schrottkrabbe | Bestehender runder rostiger Panzer aus Hafenmaterial; Messingplatte links | Territorial; Warnpose vor Stoß, klare Schwachstelle. |
| Klauermöwe | Schlanke Möwensilhouette, große neugierige Augen, ausladende Flügel und schnappender Schnabel | Opportunistisch/frech; Blick, kurzes Anvisieren und auffällige Flugbewegung als Vorlauf, nicht permanent aggressiv. |
| Faulrobbe | Weiche runde Form, breite Flossen, schwere ruhige Körpermitte | Friedlich/humorvoll; gedehnte Stauch-/Federbewegung vermittelt Elastizität, keine feindliche Warnfarbe ohne Gefahr. |
| Kugelbläser | Rundlicher elastischer Körper, sichtbare Backen-/Kiemenform, klarer Auslass | Reaktiv; sichtbares Aufblähen und gerichtetes Ausatmen; tatsächliche Auswirkung nur wenn Gameplay sie vorsieht. |
| Schrottkoloss | Breite massige asymmetrische Silhouette aus groben Hafenteilen | Selten/mächtig; langsam auffälliger Vorlauf, kräftige Schatten-/Staubreaktion, früh erkennbare Gefahr und lesbarer Rückzugsraum. |

Neutrales, territoriales, reaktives und bedrohliches Verhalten sollen sich schon aus Distanz durch Pose, Bewegung und Sound unterscheiden. Nicht jede Kreatur bekommt Lebenspunkte, aggressive Warnringe oder einen Angriff. Gefahr darf dramatisch sein, aber kein unvorhersehbarer Treffer aus der Verdeckung. Individualkonzepte erst nach gemeinsamem Scope/Abnahme; keine Serienproduktion.

## 6 · HUD, Icons, Lesbarkeit
01_Gezeitenbucht_Gameplay.png ist HUD-Konzept, nicht exakter Screenshot. 04_Iconatlas.png plus einzelne 128×128 RGBA-PNGs zeigen die neue ikonografische Familie: dunkler teal Rand, helle Kante, begrenzte Pixelcluster, Materialfarbe.
- Oben: Zone, aktueller Fund/Beutel, dauerhaft sichtbare **Ausdauer** (warm) und **Energie** (cyan mit Blitz), klare numerische Werte. Nicht kollidierende Safe Areas und Touch-Flächen.
- Unten: Schlägerauswahl Putter / Wedge / Driver, ihre tatsächlichen Ausdauerkosten (B68-Test 1/2/3) und deutlich ausgewählter Club; Kraft als kontinuierliche Leiste beim Zielen. Bremse und Schub als im Rollen verfügbare aktive Fähigkeiten; deaktivierter Zustand und Kosten aus aktueller Fähigkeit. Der Wert im Konzept ist illustrativ.
- Kontextsensitive Controller-Hinweise (Schlag/Abbrechen/Ziel/aktive Fähigkeit) aus Mapping anzeigen, nicht fiktive Tasten. Touch- und Controller-Steuerung unverändert lassen; keine zusätzlichen Pflichtinteraktionen. Golfbag/Shop später auf gleichem visuellen System.
- UI: klare gut lesbare Schrift, Pixel-Look primär durch Ränder/Icons. Keine dekorative Minischrift. Touch-Ziele mindestens ca. 44 pt, Kontrast auch bei hellem Wasser. 
- Alle Icons werden in UI auf kleiner Größe geprüft, besonders Messing/Kupfer sowie Ausdauer/Energie. Typische 32–48 px Darstellung; 128 px Quellen. Noch fehlende Gold-/Bonusvarianten werden erst mit Menü/Beutel-Scope ergänzt.
- „Nebenziel“-Icon ist aktuell eine Boje mit Flagge; „Hauptziel“ Leuchtturm. Klare Texte ergänzen beide, keine alleinige Symbolabhängigkeit.
- Aufgeräumt in der Entdeckungskamera: nur notwendige Info persistent (Energie, Ausdauer, ausgewählter Schläger, tatsächliche Fähigkeit/Status); kontextabhängig Kraft, Zielhilfe, Warnungen, Eingabehinweise. Keine flächige UI über dem Ball, keine Vollkarten-Miniatur, die Geheimnisse verrät. iPhone-Touch mit sicheren, großen Aktionsflächen, iPad-Controller mit Fokuszuständen und sparsamen Eingabehinweisen. Keine zusätzliche Pflichtsteuerung.
- Separate Gebietskarte als sich vervollständigende Übersicht: unerkundete Bereiche zurückhaltend und ohne genaue Wege, Geheimnisse oder Kreaturen; erkundete Topografie und verifizierte Landmarken illustrativ kartiert. Kein frei beweglicher Ersatz für die Spielkamera. Fortschritts-/Entdeckungsdaten kommen aus autoritativer Gameplay-Logik. Kartenumfang und Speicherung mit Game Design/Management entscheiden.

## 7 · Effekte (P0 für Build 70)
Siehe 05_VFX_Atlas.png und vfx/ (12 einzelne transparente Standbilder). Animation, Material, Timing und Event-Bindung im B70 umsetzen und testen.
Kein Gameplay-Event durch einen dekorativen Effekt auslösen. Ereignisse aus Simulation, keine physischen Partikelkörper. Alle Vorschläge optional skalier-/deaktivierbar (weniger Blitze/Shake); VFX bleiben innerhalb Bildschirmkontrast und verschleiern keine Flugbahn. 
| Event | VFX | Richtwert |
|---|---|---|
| Putter | 2–4 helle Staublinien am Treffpunkt | 80–160 ms |
| Wedge | Sandstaub und kurzer Startbogen/abgelöster Schatten | 160–240 ms |
| Driver | kurzer heller Startimpuls, schmale Bewegungsstreifen | 160–250 ms |
| Ball aufrollen | dezenter Staub nur bei hoher Bewegung auf geeignetem Boden | ausrollend |
| Landung / Kante | 3–6 Bodenteilchen (Materialfarbe), Schatten rückt an Ball | 120–250 ms |
| Bremse | kurzer kreisförmiger creme-kühler Staubzug, spürbare Abnahme der Spur | 180–260 ms |
| Schub | cyanfarbene Pfeil-/Keilspur, kein dauerhaftes Glühen | 120–250 ms |
| Gegner-Warnung | gestrichelter Gefahrenring + Zangengeste | autoritativer Timer |
| Treffer / Weakpoint | normal weiß/creme; stark kantiger goldener Stern (+ echte Zahl), kurze Gegner-Reaktion | 100–200 ms |
| Drop/Pickup | Ressource klar sichtbar, kleine Partikel zur HUD-Position erst nach Aufnahme | 150–300 ms |
| Einlochen/Exit | Loch-Schatten, Ball senkt sich erst bei bestätigtem Ereignis; Flaggen-/Bojenfeedback | 250–500 ms |
| Wasser | kleine Schaumcluster, Spritzer nur bei tatsächlichem Kontakt | Loop / 200 ms |

## 8 · Sound (eigenständiges Audio)
Küstenwind, Meer, Holz, Metall, Kies, dezente komische Klangakzente. Klare kurze Transienten mit trockener Lesbarkeit; keine nachgeahmte Musik oder bestehende Effekte. Soundbus: Music, Ambience, SFX, UI mit getrennten Lautstärkereglern. B70: Schlag (Putter/Wedge/Driver), Metalltreffer/Weakpoint, Pickup, Bremse/Schub, Wasser/Untergrund, Warnung, Sieg/Exit. Zuerst vier kurze Proben (WAVs im Paket; Hörtest offen); danach Variation, Pegelabgleich, Einbindung und Tests. Cue-ID bleibt verbindlich, Datei-Version austauschbar. Keine permanenten nervigen Roll-Loops. Musik später, wenn Atmosphäre der Bucht abgenommen.

## 9 · Entdeckungen, Küstenchronik und Club (langfristig)
- Seltene Schiffswracks: markante gebrochene Silhouetten, alte Planken und halb versunkener Bug als leise Neugier-Hinweise; Schmugglerverstecke: verdeckte Nischen, Spuren von Nutzung statt übergroßer Hinweisschilder. Alte Golfanlagen: verwitterte Abschlags-/Flaggenreste, überwucherte Steinkanten, Eigenart der früheren Küste. Grotten: kühler dunkler Eingang mit begrenzter Sicht. Wanderflut-Phänomene: wiederkehrende sonderbare Spuren und ungewöhnliche Anordnungen ohne laut aufdringliche Erklärung. Seltenheit, Orte und Freischaltung durch Game Design.
- Küstenchronik: illustriertes Nachschlagewerk in warmer maritimer Papier-/Skizzenoptik mit klar lesbarer Schrift; Einträge für tatsächlich entdeckte Regionen, Kreaturen, Artefakte und Rätsel. Unbekanntes nicht visuell vorwegnehmen. Skizzen/Portraits sind eigenständig und entstehen erst mit finaler Gestaltung.
- Regionsübersichten und Entdeckungseinträge: visuell konsistente Silhouetten, Ortsmarker und Materialmotive; Status verständlich, kein Fülltext oder redundante Anzeige.
- Clubhaus als begehbare Strandbar mit Golfidentität: sichtbare Ausbaustufen und Orte für Trophäen, Artefakte, seltene Sammlerstücke und Erinnerungen. Die persönliche Reise spiegelt sich im Club wider; visuelle Dekorationen nur aus tatsächlich erworbenen/freigeschalteten Objekten. Unterschiedliche Spielerabenteuer dürfen sichtbar unterschiedliche Clubs ergeben. Art-/Bau-/Speicherumfang später abstimmen.

## 10 · Produktion und Definition of Done
### B69 (historischer Meilenstein; freigegeben) — visuelle Schnittstelle
- Prozedurale Regionsmodule, Pivot/Footprint/Sockel/Tags definieren; Datenquelle, Cache, Rendering und tatsächliche Kollisionsflächen getrennt.
- Platzhalter in Gras-, Sand-, Rampen-, Küsten- und Stegmodule iterativ ersetzen. Landmarken einsetzen. Ein bis zwei repräsentative Seeds als reproduzierbare Testfälle.
- Keine großflächige Assetproduktion vor kompatiblen Maßen und visueller Freigabe.
### B70 (historischer Grafiktest; persönliche Abnahme offen) — erster Gameplay-Vertical-Slice
- Ein zusammenhängender spielbarer Gezeitenbucht-Loop mit Wasser/Beleuchtung, Ball, Krabbe, UI, Audio und VFX. Nur visualisierte Geometrie, die der tatsächlichen Simulation entspricht.
- Primäre Actions und Gegnerzustände testen; sichtbare Energie auch im Rollen; korrektes Highlight, Warnung und HP; lesbare Ziele; Unterbrücke, Schatten, Flugbahn und Schlagbestätigung funktionieren auf Touch und Controller.
- Vergleich vorher/nachher: gleiche Test-Seeds, kein Eingriff in Golfphysik/Kampfwerte ohne separate Entscheidung. IPA-Testrelease inkl. Changelog und README; Nutzer nimmt Grafik, Atmosphäre und Steuerung ab.
### Nächster visueller Prüfmeilenstein (Buildnummer durch Projektmanagement)
1. Aktuellen Grafiktest persönlich abnehmen; dokumentierte Grenzen von B70 berücksichtigen. Die neue Zielregion, Kamera und Sichtbarrieren als Konzept mit Game Design/Management abstimmen.
2. Gemeinsam einen reproduzierbaren zusammenhängenden Graybox-/Renderabschnitt mit offenen und dichten Landschaftsfamilien, Übergängen, Gelände-/Höhenlesbarkeit und Kamera entwerfen. Technische Voraussetzungen für echte Höhen und Unterführungen separat klären. Kein Eingriff in Physik, Regeln, Generator- oder Spielstandsformat ohne Management/Design.
3. A/B-Test bei gleichen Seeds auf iPhone 16 und iPad M1: bisheriges Vollfeld vs. Ballkamera, normal vs. Zielmodus, Übersicht in offenem Abschnitt vs. dichte Passage, Verdeckung mit lokaler Transparenz. Prüfen: Orientierung, Ziel-/Balllesbarkeit, Geheimnisse nicht vorweggenommen, Wege und Höhe verständlich, keine unbeabsichtigten Rotationen, Kontrollen und Frametimes stabil. Gebietsdichte und Kamera gemeinsam abnehmen, nicht nur Screenshot-Qualität.
4. Erst danach mit Management Assetbudgets, LODs, Texturgrößen, Effekte und finale Modulbibliothek beschließen und größere Assetproduktion starten. Weitere Kreaturen, Regionen, Clubwirtschaft, Clubhaus, 2D-Charaktere, Chronik, Story und Sammlerstücke sind nachfolgende Arbeitspakete; keine neue Buildnummer oder Roadmap-Verschiebung durch Art Direction allein.

### Technische Arbeitswerte, nicht bereits verifiziert
Godot-Mobile-Ziel, iPhone 16 und iPad Pro M1. 60fps angestrebt, auf Gerät prüfen; 30fps als expliziter Fallback nur nach Entscheidung. Gemeinsame kleine Texturatlanten (z. B. 64/128/256 pro Moduldetail), nearest-/Mip-Filter am Zielgerät vergleichen; Meshes mit einfachen Silhouetten und sparsamen Materialien, Instancing und nur wenige aktive Schattenlichter. Keine extremen Posteffekte. Asset-Pfade/Import-Settings im Repo nach bestehendem Standard, PNG-Icons mit Alpha, GLB für echte Meshes nach Modulvertrag. Visuelle Assets und Audio getrennt versionieren. Bei Einbindung QA: Profiling, Safe Areas, Controller, Aufnahme der schwachen Seite, konsistente Animationen, Zielhilfe/Abschlag-Regressionscheck, Soundpegel, Seed-Konnektivität. 

## 11 · Konzepttafeln zur gemeinsamen Abnahme (v1.1)
- [Gezeitenbucht – zusammenhängender Regionsentwurf](konzepte-v1.1/01_gezeitenbucht_region.png): bewusst breite Entwicklerübersicht, nicht die tatsächliche Spielkamera. Dichte, Wege, Höhenprofil, Landmarken und unterschwelliges Geheimnis diskutieren.
- [Entdeckungskamera – Zustandsvergleich](konzepte-v1.1/02_entdeckungskamera.png): links regulärer Blick, Mitte Zielmodus (leicht erweitert), rechts lokale Teiltransparenz an der Brücke. Die drei quadratischen Ausschnitte illustrieren die Zustände; sie sind weder maßstäbliche Ansichten noch Zielauflösungen. Die Treppe in der Illustration ist keine zugesagte Ballroute. Kein finaler Kamerawinkel, HUD oder technischer Nachweis.
- [Natürliche Modulübergänge und Höhen](konzepte-v1.1/03_moduluebergaenge.png): Wiese/Sand, Hafenanschluss, Rampe/Terrasse, Unterführung. Keine finalen Meshes; verbindliche Geometrie erst nach Vertrag und Test.

Die neuen Bilder sind illustrative Art-Direction-Konzepte. Sinn und Abnahme: die Welt soll aus natürlichen Küstengebieten und entdeckbaren Zusammenhängen bestehen, nicht wie aus Minigolfbahnen zusammengesetzt wirken. Technische Machbarkeit, Spielweg, Sicht und Performance separat in Godot nachweisen.
