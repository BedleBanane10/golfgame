# Tee & Tide · Art Bible 3.0
**Pixel Living Coast · 02.01.2027 · Gezeitenbucht**

[Produktion und Gerätetest](Produktion.md) · [Bild- und Klangregister](Referenzen.md) · [Technikstand B80](../../BUILD80.md)

![D · Abschlag über die Küstenwiese mit Schrottkrabbe und versunkenem Golfcart](bilder/Abschlag.webp)

**Leitbild.** Ein sonniger Nachmittag am alten Golfclub. Vor dem Ball steht eine Krabbe, die sich aus einem Golfschläger eine Schere gebaut hat. Neben dem Steg beansprucht eine Möwe das letzte trockene Stück eines versunkenen Golfcarts. Der Spieler sieht zuerst seinen nächsten Schlag. Beim zweiten Blick entdeckt er, was die Flut mit diesem Ort gemacht hat.

**Geltung.** D ersetzt die Bucht-Tafel aus v2 als Hauptreferenz für neue Arbeiten. A liefert die Ruhe der Spielfläche, B die Mimik und das Pixelraster, C die gewachsene Küste. Die Regeln unten haben Vorrang vor den generierten Bildern. Die Tafeln zeigen Gestaltungsideen. Für Kollision, Kosten, Trefferseiten und Sicht gelten die Spielregeln. Die Freigabe von Spielständen, Builds und Produktionsbudgets bleibt getrennt.

| Status | Bedeutung |
|---|---|
| Gestaltungsrichtung | D, klare räumliche Wege, ausdrucksstarke Pixelsprites, kontinuierliche Anzeigen und situationsabhängige Kamera |
| Im Test | B80 mit Kuppenflug, flachem Driver, vier Krabbenansichten und rundem Schacht. B69 bleibt die freigegebene Expedition. |
| Offen | Sichtbarkeit der Startlinie, Bewegungsgefühl und Brückenkollision nach Gerätefeedback. Steg und Grotte unten sind Bildstudien. |
| Erst nach Spieltest | Große Assetserien, weitere Regionen, finale Auflösungen, Zeitwerte und Effektbudgets |

## 1 · Identität

**Tee & Tide** ist der gewählte internationale Titel. **Hafengrün** ist der ursprüngliche Golfclub, den man wieder aufbaut. **Wanderflut** heißt das Phänomen, **Gezeitenbucht** die erste Region. Eine mögliche Beschilderung am Anleger lautet „Golfclub Hafengrün · Gäste willkommen, Möwen unter Vorbehalt“. Für technische Namen, Speicherpfade und historische Releases gilt der bisherige Stand. Marken- und Domainprüfung bleiben vor Veröffentlichung offen.

![Menü an der Strandbar](../v2/bilder/Menue.webp)

Die geschwungene cremefarbene Wortmarke trägt feine Golfballvertiefungen. Das & bildet eine türkise Welle, die Flagge setzt einen korallroten Akzent. Auf kleinen Flächen dient T&T als Emblem. Die Markierung auf dem Ball darf bei Entfernung verschwinden. Für die Store-Grafik die Ballbahn deutlicher als das Surfbrett gewichten.

Am Tresen stehen Boombox und Golfbag. Bei vorhandenem Spielstand ist Fortsetzen die erste Wahl. Ohne Spielstand führt Neues Spiel. Optionen bieten getrennte Lautstärken und reduzierte Effekte. Die Boombox pulsiert dezent, die Möwe versucht gelegentlich einen Ball zu stehlen. Hintergrund, Bewohner, Schrift und Bedienelemente separat umsetzen.

## 2 · Material und Pixelraster

| Element | Verbindliche Darstellung |
|---|---|
| Gelände, Felsen, Gebäude, Stege, Boote, Möbel, Fahnen, Boombox, Himmelsverlauf | Stilisierte 3D-Formen, glatte Kanten, matte Materialien und echte Beleuchtung. Keine sichtbaren Pixeltexturen auf Flächen. |
| Golfball, Schläger und Loch | Räumliche Modelle. Ball mit Vertiefungen, lesbarer Rotation und getrenntem Bodenschatten im Flug. |
| Menschen, Gegner, Tiere, Porträts | Echte Pixel-Art. Figuren als räumlich verankerte 2D-Sprites mit passendem Bodenkontakt. Porträts dürfen ein feineres Raster haben. |
| Pflanzen, Wasser, Effekte | Stämme, große Büsche, Wasserfläche, Strömung und Spur räumlich. Blüten, einzelne Grasgruppen, Schaumkanten, Glitzerpunkte, Spritzer und Funken in Pixel-Art. |
| Oberfläche und Fundstücke | Moderne Schrift, glatte Linien und Balken. Pixel-Icons, Statuszeichen, Emotes, Schadenszahlen und Gegenstände. Pixelbeute bewegt sich räumlich. |

Die Orientierung 55 % 3D, 30 % Pixel-Art und 15 % Mischformen beschreibt den Eindruck. Daraus folgen keine technischen Budgets. Kein globaler Pixelfilter. Bei vergleichbaren Figuren Pixelgröße, Blickrichtung, Lichtseite und Schatten prüfen. Bewegte Sprites dürfen auf Distanz weder flimmern noch scheinbar über den Boden gleiten.

Klippen erhalten ungleichmäßige Bruchkanten. Gebrauchsspuren konzentrieren sich an Tritten, Beschlägen und Wasserlinien. Freie Spielbereiche brauchen ruhige Flächen. Gleichförmig abgerundete Felsen, künstlich verteilte Details und flächiger Glanz schwächen die Lesbarkeit.

**Startpalette für Tests** · Gras #6DA358 · Sand #E7C68E · Fels #887A69 · Holz #B9824E · Messing #E9B44D · Gefahr #F16A53. Petrol als Kontur, Türkis für Wasser, Cyan mit Blitz für Energie. Symbole und Bewegung tragen Information auch ohne Farbe.

### Drei Regeln für den Bildaufbau

1. **Freie Mitte.** Vom Ball bis zur ersten Entscheidung bleibt der Untergrund ruhig. Keine gekachelten Grasmuster. Ein Hindernis braucht eine klare Silhouette, einen sichtbaren Fußpunkt und eine passende physische Grenze.
2. **Lebendige Ränder.** Blüten und kurze Halme in ungleichen Gruppen setzen. Eine Seite darf ganz frei bleiben. Flaschenpost, Treibgut und alte Tees sparsam verteilen. Fundstücke erhalten dunkle Kontur und Bodenschatten. Dekoration bleibt kontrastärmer und trägt keine Aufnahmesignale.
3. **Lesbare Ferne.** Der Leuchtturm führt den Blick. Helle gestufte Pixelwolken, ferne Felsbögen und eine vereinzelte Möwe geben Tiefe. Sichtlinien zu Geheimnissen durch echte Geländeformen begrenzen.

**Licht.** Warmes Seitenlicht, kühle Schlagschatten, matte Flächen. Für die erste Materialprobe die Sättigung des D-Bildes leicht senken. Haut, Sand und Messing im Schatten unterscheiden. Raster auf ganze Spritepixel ausrichten, nächster Nachbar als Ausgangspunkt. Bei Zoom und Kameradrehung Flimmern am Gerät prüfen. Große 3D-Flächen behalten glatte Konturen.

## 3 · Küste, Wasser und Entdeckung

Die mittelgroße Region verbindet Wiesen, Sandbänke, Hafen, Klippen, Tümpel und Grotten. Offene Schussräume wechseln mit dichten Durchlässen. Ein Leuchtturm hilft bei der Orientierung. Der Verlauf von Strand, Bewuchs und Felskante verdeckt Modulgrenzen. Alte Golfwagen, verwitterte Abschläge und Fundorte erzählen die Vorgeschichte. Einen Automaten auf einer Felsinsel sparsam als Pointe einsetzen.

| Ebbe | Flut |
|---|---|
| ![Kurzer Sandweg](../v2/bilder/Ebbe.webp) | ![Erhöhter Weg bleibt](../v2/bilder/Flut.webp) |

Die Bilder erläutern die Wegidee. Eine Route darf erst sichtbar als offen erscheinen, wenn die Simulation sie freigibt. Alte Pegellinien, nasser Sand und Treibgut markieren Veränderungen. Im Flachwasser scheint der Boden durch. Bewegte Schaumstreifen zeigen Richtung und Tempo der Strömung. Bei steigender Flut nehmen Wellen und Spritzer zu. Reflexe bleiben hinter dem Ball zurück. Der Kontakt erzeugt Wellenringe, Bugwasser und aufgewirbelten Sand nach tatsächlicher Bewegung.

Die Wanderflut hat primär natürliche Ursachen. Von Anfang an variieren Wege und Wasserstand. Später treten starke Strudel, Nebel und freigelegte Wracks auf. Rätselhafte Anomalien und unerklärliche Ruinen bleiben dem Endgame vorbehalten. Keine frühen Fantasyportale.

Windgeformte Gräser und kleine Blüten bilden Gruppen an Rändern. Gepflegte Flächen bleiben schlicht. Einzelne krumme Bäume markieren Klippen. Große exotische Blätter für spätere Regionen aufheben. Windrichtung an Gras, Fahne und Wasser abstimmen. Zusätzliche Bremswirkung oder Kollisionen benötigen eine Spielregel.

### Grotte · Lichtwechsel

![Grotte mit Anker, Einsiedlerkrebs und einem hellen Ausgang](bilder/Grotte.webp)

Der Anker am Rand erzählt von der Flut. Ein kleiner Einsiedlerkrebs bewegt sich quer dazu. Die warme Sandspur führt an einem kühlen Tümpel vorbei. Den Ausgang hell halten, ohne den Ball im Gegenlicht zu verlieren. Wasserreflexe an der Decke entsättigen und langsam bewegen. Türkis bleibt reflektiertes Tageslicht. Die Leuchtturmsicht nur übernehmen, wo die Geografie sie erlaubt. Fische unter der Wasseroberfläche mit Tiefe abdunkeln. Die Muschel braucht auch auf hellem Sand Kontur.

## 4 · Kamera

Ab B72 gilt Variante C. Die perspektivische Camera3D folgt dem Ball. Neigung und Abstand wechseln weich, die horizontale Drehung folgt längeren Bewegungen. Beim Zielen bleibt sie fest. Die Messingseite bleibt im Westen der Spielwelt. Diese Regel ersetzt frühere feste Winkel.

![Drei Verfolgungshöhen als Perspektivvergleich](../v2/bilder/Kamera.webp)

| Situation | Verhalten |
|---|---|
| B · Stillstand | Ball im unteren Mittelfeld, Blick in den erreichbaren Raum. |
| A · Zielen | Leicht anheben und erweitern. Verborgene Bereiche bleiben verdeckt. |
| C2 · Bewegung | Standard für Flug und Rollen. Blick weich nachführen. Bei kurzen Putts bleibt die Kamera ruhig. |
| C1 · Unübersichtlich | Früher anheben, wenn Deckung, Gefahren oder Abpraller die Sicht erschweren. |
| C3 · Weitflug | Kurz absenken, wenn die Bahn frei ist. Vor der Landung zurück. |

Keine freie Erkundungskamera. Kamerarichtung bei Abprallern stabilisieren. Sanfte Übergänge mit Abstand zwischen Ein- und Ausschaltschwelle testen. Nur das unmittelbar verdeckende Stück eines Steges ausblenden, sofern eine echte Unterführung existiert. Eine getrennte Gebietskarte ergänzt sich durch Entdeckung. Reduzierte Dynamik hält den Blick stabil. Winkel, Zoom und Zeitanteile bleiben Testfragen.

### Steg · Höhe und Sicht

![Erhöhte Kamera mit getrennten Wegen über und unter dem Holzdeck](bilder/Steg.webp)

Die seitliche Ansicht zeigt beide Zugänge. Die Bohlen liegen bündig auf zwei Rampen. Zwischen den Stützen führt ein durchgehender Grasstreifen durch den Schatten. Licht am Ausgang verrät die Passage. Pfosten und seitliche Kanten nur dort als Sperren zeichnen, wo die Physik sie kennt. Den Bernstein oben kantig mit Einschluss zeichnen, damit er sich vom runden Ball und von Münzen unterscheidet.

Beim Umsehen bleiben Drehung, Neigung, Zoom und Rückstellung ballgebunden. Manuelle Eingabe hat Vorrang vor Nachführung. Unter dem Deck die Ballkontur lokal freistellen. Die obere Beute bleibt auf ihrer Ebene. Keine Durchsicht auf entfernte Gegner. Für Flug den Schatten auf die tatsächlich darunterliegende Fläche projizieren. Bei verdecktem Ziel die Linie am sichtbaren Abschnitt abschneiden. Zurück im Freien ohne Kamerasprung anschließen.

## 5 · Bewohner und Gegenspieler

![Haltungen der Schrottkrabbe](../v2/bilder/Krabbe.webp)

**Schrottkrabbe · scrap_crab.v1.** D bestimmt die grimmige Mimik und den übergroßen Schlägerkopf als Schere. Rostorange, gedrungen, Seilwinde mit schiefer roter Kurbel, grimmige Augen. Eine echte V-Kerbe ersetzt das gezeichnete Häkchen auf der Messingplatte. Weltlinke Trefferzone beibehalten, auch bei Kamerawechsel. Nicht automatisch spiegeln. Kurbel ist Dekoration. Beim Warten verrutscht die Winde. Die kleine Schere richtet sie wieder gerade.

Vier Ansichten nach Weltorientierung wählen. Die Krabbe darf der Kamera den Rücken zuwenden. Füße am Untergrund verankern, hinter Felsen tiefengeprüft verdecken. Die Schlägerschere ergänzt die Silhouette, ohne die Trefferzone zu versetzen.

Ruhe mit 4–6, Seitengang mit 6–8 Bildern als erste Probe. Deckung ist eine Pose. Vor dem Stoß senkt sich der Körper, die große Zange hebt sich und die Ratsche klickt. Gestrichelte Warnfläche und Richtung aus der tatsächlichen Reichweite und Warnzeit ableiten. Der Stoß löst Sand aus. Bei Niederlage kippt die Winde, eine Schraube rollt weg. Beute separat aus dem Drop-Ereignis darstellen.

**Weitere Entwürfe zur Abstimmung mit Game Design**

| Tier | Verhalten und visuelle Information |
|---|---|
| Klauermöwe | Schiefe Sonnenbrille, lose Messingmutter im Schnabel, erreichbarer Landeplatz. Kein Zugriff auf das Inventar im Entwurf. |
| Faulrobbe | Tang-Schnurrbart. Bauch federt ein, Augen öffnen sich verspätet. Friedliche Bande. |
| Kugelbläser | Backen wachsen vor dem Körper, Ring markiert Ausdehnung. Entleert sich mit Blasen. |
| Schrottkoloss | Ein gekenterter Bootsrumpf hebt sich aus dem Schlick. Schere und rieselnder Sand kündigen Gefahr an. Ausweichweg sichtbar lassen. |
| Umgebung | Fische teilen sich, Strandläufer weichen aus, Sandkrabben graben sich ein. Ruhige Silhouetten ohne Kampfsignale. |

## 6 · Schlag, HUD und Eskalation

![Schläger und Balloberflächen](../v2/bilder/Golf.webp)

Anker, Brandung, Rettungsring und Nordstern sind kosmetische Entwürfe mit gleichem Radius. Brandung zeigt Rotation deutlich. Petrol, Messing, Stahl und Korallrot verbinden die Schläger. Putter pendelt flach, Wedge schwingt steil, Eisen kompakt und diagonal, Driver mit weitem Bogen. Eisen bleibt Option. Keine Verzögerung vor dem physikalischen Schlag durch Animation.

![Vorschau des ersten Kontakts](../v2/bilder/Zielen.webp)

Oben links bleiben Ausdauer in Gold und Energie mit Blitz in Cyan durchgehend sichtbar. Beide Balken kontinuierlich aus Istwert und Maximum berechnen. 8/12 und 4/6 ergeben dieselbe Länge. Keine Spieler-HP. Region und Fundanzeige kompakt halten. Beim Zielen unten Schläger, tatsächliche Kosten und stufenlose Kraft. Kurze Vorschau, offener Landering nur bei sicher bestimmtem Kontakt. Keine vollständige Abprallkette. Beim Rollen Bremse als Ball mit Bremsspuren und Schub als Doppelwinkel. Controllerhinweise aus aktueller Belegung. Touchflächen als Startwert mindestens 44 pt und außerhalb der Systemränder.

| Treffer | Starke Kette |
|---|---|
| ![Messingkontakt](../v2/bilder/Treffer.webp) | ![Spur und Funde](../v2/bilder/Kombo.webp) |

Der Einstieg hat eine kurze weiße Spur. Später kommt Türkis hinzu. Bei starken Builds folgen Doppelspur und einzelne goldene Pixel an bestätigten Kontakten. Die lange Linie der Tafel im Spiel schnell ausblenden. Panzerkontakt erzeugt weißen Funken und dumpfen Klang. Ein bestätigter Schwachstellentreffer erzeugt einen goldenen Stern und Messingping. Nur gemeldete Schadenswerte und Kombos zeigen. Messing hüpft einmal, seltene Funde öffnen einen kurzen Fächer. Gleichzeitige Belohnungen bündeln. Ball, Warnung und Ziel haben Vorrang vor Zahlen, Loot und Zierpartikeln.

### Zielhilfe, Wasser und Loch

Die Vorschau beginnt beim ersten gültigen Zielzustand in der Ballmitte und folgt der simulierten 3D-Bahn. Rollen durchgezogen, Flug gestrichelt, erster berechneter Abpraller kurz abgesetzt. Creme mit schmaler dunkler Kontur über Sand. Kein Pfeil oder Ring an einem bloßen Bildrand. Die gestrichelten Linien beider Studien sind Platzhalter. Nach Bremse oder Schub hat die echte Bewegung Vorrang. Das Körpergefühl beim Abheben über die Trennung von Ball und Schatten vermitteln.

Bei Wasserreaktion für alle Schläger zuerst den bestätigten Kontakt zeigen, dann Pixelspritzer, Wellenring und Rücksetzung gemäß Spielregel. Keine optische Strafe erfinden. Boje mit gelber Fahne und Leuchtturm mit rot-weißen Streifen unterscheiden. Namen nur kontextuell. Fangbereich als dünne, situationsabhängige Markierung. Der runde Schacht hat einen Innenrand und Tiefe. Ball erst versinken lassen, dann Ergebnis zeigen.

### Bedienung

Links unten sitzt die Schlägerwahl mit Kosten und heller Auswahlfläche unter der Kraftanzeige. Im Test B80 kosten Putter, Wedge und Driver 1, 2 und 3. Rechts unten sitzt der korallrote Abschlag. Die Bildtafeln zeigen provisorische Fähigkeitssymbole. Für die Umsetzung die festgelegten Zeichen für Bremse und Schub verwenden. Zahlen für Ausdauer und Energie ablesbar ergänzen. Bei Controllerbetrieb große Touchflächen ausblenden, Werte und Auswahl erhalten. Pause und Umsehen bleiben erreichbar. Bei reduzierten Effekten Lichtblitze und Kamerabewegungen zurücknehmen, Warnzeiten unverändert lassen.

## 7 · Club, Geschichte und Klang

Hafengrün wächst vom reparierten Strandtresen zum begehbaren Golfclub mit sichtbaren Ausbaustufen. Im Club bewegt sich die Figur frei, auf Expeditionen steuert der Spieler den Ball. Trophäen und geborgene Artefakte erinnern an Reisen. Küstenchronik, Regionsübersicht und Entdeckungseinträge als zusammengehörige Smartphone-Apps testen. Golfbag und Shop teilen dieselben Icons. Outfits müssen Figur und Haltung erkennbar lassen. Renzo ist ein vorläufiger Figurenname. Für Porträts und Dialoge eigenständige Figuren entwickeln.

Am Anfang stehen Tresen, Golfbag und reparierte Bretter. Danach kommen Werkstatt, Shop und persönliche Ausstellungsflächen hinzu. Eine geborgene Schiffsglocke kann am Tresen hängen. Solche Spuren machen Fortschritt auch ohne Menü sichtbar. Golf bleibt durch Schlägerständer, Übungsgrün und Flaggen lesbar. Humor entsteht durch Bewohner, Reaktionen und Fundgeschichten. Outfits dürfen einzelne Figuren überzeichnen. Dialogporträts nutzen klare Augenbrauen und Mundformen, auch bei kleinen Größen.

Die permanente Küstenchronik verbindet Regionen und Figuren. Entdeckte Quellen, Bewohner, Artefakte und Phänomene erhalten Bild, Fundort und kurze Beobachtung. Ein Clubgerücht deutet einen Weg an. Die Gebietskarte zeigt nur erschlossene Zusammenhänge. Große Belohnungseffekte besonderen Funden vorbehalten und mit dem Eskalationsgrad steigern.

### Musik und Sound

Der Auftakt soll wie eine Boombox unter Freunden an der Strandbar wirken. Spürbare 808, federnde Drums, eine kurze wiedererkennbare Hook und kleine humorvolle Antworten. Wiederholungen durch Pausen und Variationen auflockern. Auf Expeditionen Platz für Wind und Kontakte lassen. Bei steigender Gefahr Rhythmus verdichten, bei Entdeckung kurz ausdünnen. In der Grotte den Raum über gedämpfte Brandung und einzelne Reflexionen hörbar machen.

**Bar mit Par** ist die vorläufige Titelmusik. 100 BPM, Tiefgang-Beat mit 808, warmes E-Piano, Gitarre und kurze Bläserantworten. Im Hauptmenü mit Boombox testen. Platzverweis und Goldene Stunde bleiben alternative Ideen. Dynamische Schichten und nahtloser Loop sind offen.

Musik, Küstenatmosphäre, Spielgeräusche und UI getrennt regeln. Wind und Wasser bilden den Hintergrund. Holz, Sand, Stein und Metall klanglich trennen. Der Abschlag sitzt auf dem Kontakt, der Ping auf dem Treffer und das Klirren auf der Aufnahme. Keine dauerhafte Rollschleife. Bei Ketten Warnungen und Ballkontakt vor dekorativen Fundtönen priorisieren.
