# HAFENGRÜN — Art Bible v1.0
**Stand 29.12.2026 · Art Direction · Ziel: Build 69–70**

## 1 · Gestaltungskern
Hafengrün ist ein humorvolles Golf-Adventure an einer eigenartigen Küste. Die Welt ist einladend, lebendig und manchmal kurios: ein Golfball, der ein rostiges Krustentier besiegt, ist genauso wichtig wie ein schöner Sonnenuntergang. Das Spielgefühl soll zwischen gemütlichem Küstenabenteuer, physikalischer Präzision und überraschend eskalierenden Builds liegen. Dave the Diver ist Referenz für Stimmung, Humor und den Kontrast zwischen Abenteuer und Alltag, nicht für konkrete Figuren, Karten, Musik oder Assets.

**Abgenommen:** 2.5D-Hybrid; echte räumliche Umgebung mit stilisierter, mittelstarker Pixeloptik; Golfclub als Strandbar mit Golfidentität; lustige eigenständige Charaktere; Energieanzeige durchgehend; sichtbare Höhen/Tiefen und perspektivische Entwicklung; die einzige direkt gesteuerte Figur in Expeditionen ist der Golfball. Im Club freie Charakterbewegung.
**Neu vorgeschlagen, zur Abnahme:** genaue Palette, Formen, Gezeitenbucht-, Krabben- und Iconkonzepte, Kamerawinkel und technische Budgets. Die Konzepte sind keine finale Weltgeometrie. Abnahme anhand Build 70 und dieses Pakets.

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

## 3 · Gezeitenbucht als Vertical Slice (B69–70)
Siehe 01_Gezeitenbucht_Gameplay.png: Designziel in einer illustrativen Spielansicht. Die Topografie, Anordnung und angezeigten Werte im Bild sind keine bindenden Spiellogikdaten. B69 nutzt die modularen Regionen der Wanderflut; B70 beurteilt eine vollständig gestaltete Beispielroute. 
- Wiederkehrende Orientierung: Leuchtturm am Hauptziel, klar unterscheidbare Boje am Nebenausgang, markanter Steg auf einer Route; Landmarken bleiben lesbar trotz variabler Küste.
- Terrain: Gras, Sand, Fels, Wasser, Rampen, Kanten, Holz. Optische Höhen entsprechen simulierten Höhen und begehbare Bereiche entsprechen Kollisionsdaten. Kein dekorativer Eindruck eines erreichbaren Weges in gesperrtes Terrain.
- Kamera: Ausgangspunkt erhöhte schräge, orthografische Sicht (ca. 35–45° Neigung als Testparameter), sanftes Following des Balls, keine abrupten Zooms oder Rotationen beim Zielen. Perspektiven als späterer kontrollierter Test, nicht Input-Umbau. Gut sichtbarer Ball auch hinter Kanten; bei Überdachung/Brücken bestehende Transparenzlogik beibehalten, nicht Physik ändern.
- Ball weiß/creme, gezielte dunkle Kontur und kleiner Kontaktfleck am tatsächlichen Boden. Ballhöhe ist anhand Schatten, Trennung und Flugbahn erkennbar. Schatten darf nicht mit Zielhilfe konkurrieren. Ein Ballbildschirm-Durchmesser als Test 12–20 px bei typischer Mobilansicht (skalieren, prüfen).
- Zielhilfe: Linie nur während des Zielens abhängig vom aktuellen System, klarer Kraftindikator; nicht permanent anzeigen. Der Ball darf vollständig ausrollen. Das Loch erhält eine echte dunkle Vertiefung, klaren Rand und Landmarke; Boje (Nebenausgang) vs Leuchtturm (Hauptziel) nicht verwechseln.
- Wasser: ruhige, kleine Schaumcluster, scrollende Wellen gliedern Küste; keine zusätzliche Strömung oder Kollision ohne Gameplay-Entscheidung. Animierte Welle pro Material/Instanzen, keine Einzelpartikel-Flut.
- Licht: warmes Hauptlicht von einer Seite; kühler weicher Fill, konsistente Schattenrichtung; zunächst eine Tageslichtstimmung. Feine kontaktnahe Schatten zuerst, AO/weitere Effekte erst nach Profiling.
- Technischer Anschluss: die Expedition in B68 nutzt eine autoritative planare Simulation mit z/vz, Höhen/Wänden/Rampen. Nicht durch neue RigidBody-Physik ersetzen! Visuelle 3D-Adapter lesen die aktuellen Welt-/Höhen-/Objektkoordinaten. 3D-Modelle nie zur zweiten Quelle der Kollisionsregeln machen. Das existierende 3D-Lab ist nur eine technische Referenz.

## 4 · Modulregeln und Wanderflut
Das Modulbild 03_Module.png zeigt 12 visuelle Familien, keine importierbaren Meshes. IDs und Produktionsprioritäten stehen in Asset_Manifest.csv.
- Jedes Modul hat stabilen Asset-ID, Footprint in Weltkoordinaten, Pivot z=0 an der Unterseite/Mitte, +Y oben in Godot, einheitliche dokumentierte Nordrichtung, erlaubte Rotationen, Ein-/Ausgangssockel, Höhenprofil und Tags. Der Generator wählt die Daten; Renderer ordnet Assets zu. Verbindungen nur zwischen kompatiblen Höhen, Breiten und Terrain-Tags. Maße werden erst am Generator B69 abgenommen. Nicht aus dem Bild abmessen.
- Grundtypen: begehbares Gras/Sand; flache und erhöhte Kante (gerade/innere/äußere Ecke); Rampe auf kompatible Höhe; Wasser-/Uferübergang; Steg/Brücke und passende Anschlussstücke; Fels/Wand; Landmarken. Module über sichere Referenzflächen verbinden, Übergänge systematisch testen.
- Dekoration: Seed-deterministische Wahl aus separaten Varianten, nie im Schlagpfad, vor Pickup/Loch oder an Entscheidungspunkten. Dekor ohne Kollision kennzeichnen. Wiederverwendung mit Rotation und Farbvarianten, sofern keine spielerisch gerichteten Merkmale.
- Feste Landmarks und Ziel-/Ausgangsmarker von dekorativen Modulen unterscheiden. Art-Seed nicht mit Gameplay-RNG koppeln.
- Prüfungen: kein Loch/Überstand an Naht, keine falschen Höhen, keine abgeschnittenen Schatten, keine ungewollten Kollisionsflächen, Unterbrücke verdeckt Ball nie, alle Ziele lesbar.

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

## 6 · HUD, Icons, Lesbarkeit
01_Gezeitenbucht_Gameplay.png ist HUD-Konzept, nicht exakter Screenshot. 04_Iconatlas.png plus einzelne 128×128 RGBA-PNGs zeigen die neue ikonografische Familie: dunkler teal Rand, helle Kante, begrenzte Pixelcluster, Materialfarbe.
- Oben: Zone, aktueller Fund/Beutel, dauerhaft sichtbare **Ausdauer** (warm) und **Energie** (cyan mit Blitz), klare numerische Werte. Nicht kollidierende Safe Areas und Touch-Flächen.
- Unten: Schlägerauswahl Putter / Wedge / Driver, ihre tatsächlichen Ausdauerkosten (B68-Test 1/2/3) und deutlich ausgewählter Club; Kraft als kontinuierliche Leiste beim Zielen. Bremse und Schub als im Rollen verfügbare aktive Fähigkeiten; deaktivierter Zustand und Kosten aus aktueller Fähigkeit. Der Wert im Konzept ist illustrativ.
- Kontextsensitive Controller-Hinweise (Schlag/Abbrechen/Ziel/aktive Fähigkeit) aus Mapping anzeigen, nicht fiktive Tasten. Touch- und Controller-Steuerung unverändert lassen; keine zusätzlichen Pflichtinteraktionen. Golfbag/Shop später auf gleichem visuellen System.
- UI: klare gut lesbare Schrift, Pixel-Look primär durch Ränder/Icons. Keine dekorative Minischrift. Touch-Ziele mindestens ca. 44 pt, Kontrast auch bei hellem Wasser. 
- Alle Icons werden in UI auf kleiner Größe geprüft, besonders Messing/Kupfer sowie Ausdauer/Energie. Typische 32–48 px Darstellung; 128 px Quellen. Noch fehlende Gold-/Bonusvarianten werden erst mit Menü/Beutel-Scope ergänzt.
- „Nebenziel“-Icon ist aktuell eine Boje mit Flagge; „Hauptziel“ Leuchtturm. Klare Texte ergänzen beide, keine alleinige Symbolabhängigkeit.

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

## 9 · Produktion und Definition of Done
### B69 (nach B68-Abnahme) — visuelle Schnittstelle
- Prozedurale Regionsmodule, Pivot/Footprint/Sockel/Tags definieren; Datenquelle, Cache, Rendering und tatsächliche Kollisionsflächen getrennt.
- Platzhalter in Gras-, Sand-, Rampen-, Küsten- und Stegmodule iterativ ersetzen. Landmarken einsetzen. Ein bis zwei repräsentative Seeds als reproduzierbare Testfälle.
- Keine großflächige Assetproduktion vor kompatiblen Maßen und visueller Freigabe.
### B70 — erster hochwertiger Gameplay-Vertical-Slice
- Ein zusammenhängender spielbarer Gezeitenbucht-Loop mit Wasser/Beleuchtung, Ball, Krabbe, UI, Audio und VFX. Nur visualisierte Geometrie, die der tatsächlichen Simulation entspricht.
- Primäre Actions und Gegnerzustände testen; sichtbare Energie auch im Rollen; korrektes Highlight, Warnung und HP; lesbare Ziele; Unterbrücke, Schatten, Flugbahn und Schlagbestätigung funktionieren auf Touch und Controller.
- Vergleich vorher/nachher: gleiche Test-Seeds, kein Eingriff in Golfphysik/Kampfwerte ohne separate Entscheidung. IPA-Testrelease inkl. Changelog und README; Nutzer nimmt Grafik, Atmosphäre und Steuerung ab.
### B71–73 / 74+
Clubwirtschaft-Icons, begehbares strandbarartiges Clubhaus mit Ausbaustufen, 2D-Charaktere und Porträts/Dialoge/Charakterwahl, Golfbag und Shop; erst nach Style-Abnahme größere Assetpakete für weitere Regionen und Story.

### Technische Arbeitswerte, nicht bereits verifiziert
Godot-Mobile-Ziel, iPhone 16 und iPad Pro M1. 60fps angestrebt, auf Gerät prüfen; 30fps als expliziter Fallback nur nach Entscheidung. Gemeinsame kleine Texturatlanten (z. B. 64/128/256 pro Moduldetail), nearest-/Mip-Filter am Zielgerät vergleichen; Meshes mit einfachen Silhouetten und sparsamen Materialien, Instancing und nur wenige aktive Schattenlichter. Keine extremen Posteffekte. Asset-Pfade/Import-Settings im Repo nach bestehendem Standard, PNG-Icons mit Alpha, GLB für echte Meshes nach Modulvertrag. Visuelle Assets und Audio getrennt versionieren. Bei Einbindung QA: Profiling, Safe Areas, Controller, Aufnahme der schwachen Seite, konsistente Animationen, Zielhilfe/Abschlag-Regressionscheck, Soundpegel, Seed-Konnektivität. 
