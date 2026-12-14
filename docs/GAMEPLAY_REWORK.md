# Hafengrün – Gameplay Simplification & Stat System Update

## 1. Ziel

Überarbeite den bestehenden Chain-Reaction-Prototyp anhand des neuen Nutzerfeedbacks.

Das Energiesystem gefällt grundsätzlich und soll erhalten bleiben. Seine Aufladung ist momentan jedoch zu kompliziert. Viele Items haben zu viele Bedingungen, sind zu stark voneinander abhängig oder besitzen schwer verständliche Auswirkungen auf die Ballphysik.

Das neue verbindliche Designprinzip lautet:

**Einfache Regeln, verständliche Gegenstände, komplexe Spielmöglichkeiten.**

Die Komplexität des Spiels soll durch unterschiedliche Ausrüstungskombinationen, interaktive Golfbahnen und spielerische Entscheidungen entstehen, nicht durch komplizierte Itembeschreibungen.

## 2. Bestand prüfen

* Analysiere den aktuellen Repository-Stand und die bereits implementierten Chain-Reaction-Mechaniken.
* Berücksichtige AGENTS.md und die bestehende Projektdokumentation.
* Verwende die bestehende Godot-Architektur.
* Sichere den letzten funktionierenden Entwicklungsstand.
* Entwickle die Änderungen in einem separaten Branch.
* Vermeide einen vollständigen technischen Neustart.

Dieser Auftrag hat bei Designwidersprüchen Vorrang vor den bisherigen Chain-Reaction-Vorgaben.

## 3. Universelles Energiesystem

Entferne die unterschiedlichen buildabhängigen Regeln zur grundlegenden Energieerzeugung.

Implementiere physische Energiekugeln auf den Golfbahnen.

Vorläufige Grundregeln:

* Jeder Ball kann Energiekugeln einsammeln.
* Eine Energiekugel gibt einen Energiepunkt.
* Jeder Schlag beginnt mit zwei Energiepunkten.
* Die anfängliche Energiekapazität beträgt sechs Punkte.
* Eingesammelte Energiekugeln erscheinen innerhalb derselben Bahn nicht erneut.
* Energie wird für aktive Fähigkeiten verwendet.
* Nicht verbrauchte Energie wird nicht in den nächsten Schlag übertragen.
* Münzen bleiben eine separate Ressource.

Energiekugeln können frei auf Bahnen liegen, in Kisten enthalten sein oder durch interaktive Umgebungselemente freigesetzt werden.

Die grundlegende Energieerzeugung muss für jeden Ball identisch sein.

Passive Gegenstände dürfen allgemeine Energiestatistiken verändern. Sie sollen jedoch keine komplizierten, buildabhängigen Energieregeln wieder einführen.

Alle Werte müssen zentral konfigurierbar sein.

## 4. Zentrales Statistiksystem

Implementiere ein modular erweiterbares, datengetriebenes Statistiksystem.

Vorgesehene Statistiken:

| Statistik | Bedeutung |
|---|---|
| Energiekapazität | Maximal speicherbare Energie |
| Startenergie | Energie zu Schlagbeginn |
| Energiegewinn | Energie pro Energiekugel |
| Glück | Wahrscheinlichkeit seltener Itemangebote |
| Sammelradius | Reichweite zum Sammeln von Ressourcen |
| Münzbonus | Zusätzlicher Münzgewinn |
| Shoprabatt | Reduzierte Einkaufspreise |
| Ziellinienlänge | Länge der Schlagvorschau |
| Schlagkraft | Maximale Abschlagstärke |
| Abprallstärke | Stärke von Bandenkollisionen |
| Bremsstärke | Wirksamkeit der Bremse |
| Rettungen | Verfügbare Schutzaktionen |

Implementiere zunächst nur Statistiken, die tatsächlich einen funktionierenden Gameplay-Effekt besitzen.

Zeige keine funktionslosen Platzhalterwerte an.

Jede Statistik benötigt:

* Stabile ID.
* Anzeigename.
* Kurze verständliche Erklärung.
* Grundwert.
* Effektiven Gesamtwert.
* Einheit.
* Zulässigen Wertebereich.
* Aufschlüsselung aller Modifikatoren.
* Definierte Verrechnungs- und Rundungsregeln.

Alle Gameplay-Systeme müssen dieselben berechneten Statistikwerte verwenden.

Verhindere Abweichungen zwischen angezeigten und tatsächlich verwendeten Werten.

Glück beeinflusst zunächst ausschließlich die Seltenheit zukünftiger Itemangebote. Dokumentiere die tatsächliche Berechnung und zeige den Einfluss verständlich an.

## 5. Statistikfenster

Erweitere das Inventar beziehungsweise Golfbag um einen separaten Statistikbereich.

Unterteile die Statistiken sinnvoll in:

* Energie.
* Ball und Kontrolle.
* Wirtschaft und Glück.
* Run und Schutz.

Zeige den aktuellen Gesamtwert und die Veränderung gegenüber dem Grundwert an.

Beispiel:

Energiekapazität: 6 → 10 (+4)

Durch Antippen einer Statistik kann der Spieler ihre Zusammensetzung einsehen.

Beispiel:

* Grundwert: 6
* Zusatzakku: +2
* Verbesserter Golfbag: +2
* Gesamtwert: 10

Die Werte müssen sich nach Kauf, Verkauf, Ausrüstungswechsel und Aufwertung unmittelbar aktualisieren.

Das Fenster muss auf iPhone, iPad und Windows gut lesbar und bedienbar sein.

## 6. Shop und Inventar

Zeige vor jeder Ausrüstungsveränderung eine Vorschau der tatsächlichen Auswirkungen an.

Beispiel beim Kauf eines Zusatzakkus:

* Energiekapazität: 6 → 8 (+2)
* Kaufpreis: 25 Münzen

Dies gilt auch für:

* Verkaufen.
* Aufwerten.
* Austauschen.
* Ausrüsten.
* Ablegen.

Verbesserungen und Verschlechterungen müssen durch Farben, Vorzeichen und eindeutige Darstellung unterscheidbar sein.

Die Vorschau darf den tatsächlichen Spielzustand nicht verändern.

## 7. Gegenstandskategorien

Unterscheide drei grundlegende Kategorien.

### Statistik-Items

Verändern einen oder mehrere verständliche Statistikwerte.

Beispiele:

* Zusatzakku: +2 Energiekapazität.
* Glücksklee: +3 Glück.
* Startbatterie: +1 Startenergie.
* Goldbeutel: +20 % Münzbonus.
* Adlerauge: +25 % Ziellinienlänge.
* Rabattkarte: +10 % Shoprabatt.
* Magnetring: Größerer Sammelradius.

### Aktive Items

Ermöglichen eine eigenständige Handlung während des Rollens und verbrauchen Energie.

Beispiele:

| Fähigkeit | Beschreibung | Vorläufige Kosten |
|---|---|---|
| Bremshandschuh | Bremse deinen Ball ab. | 1 |
| Nachbrenner | Beschleunige deinen Ball. | 1 |
| Magnet | Ziehe Energie und Münzen zu dir. | 1 |
| Lenkrad | Ändere die Richtung deines Balls. | 2 |
| Sprungfeder | Springe über niedrige Hindernisse. | 2 |
| Zeitspule | Setze deinen Ball zwei Sekunden zurück. | 2 |
| Abrisshammer | Zerstöre berührte Kisten und brüchige Wände. | 2 |
| Geistermodus | Durchquere die nächste geeignete Wand. | 3 |

### Spezial-Items

Verändern eine verständliche Spielregel.

Beispiele:

* Rettungsring: Rette deinen Ball einmal pro Bahn aus dem Wasser.
* Zweite Chance: Erhalte einmal pro Run einen zusätzlichen Schlag, wenn du verlieren würdest.
* Gutschein: Dein nächster Einkauf ist kostenlos.
* Energiedoppler: Die erste Energiekugel jedes Schlags zählt doppelt.
* Schatzsucher: Kisten enthalten zusätzliche Münzen.

Alle Gegenstände müssen eigenständig sinnvoll funktionieren.

## 8. Balltypen

Überarbeite die Ballmodule mit klaren, eigenständigen Eigenschaften.

Vorgesehene Auswahl:

* Standardball: Normales Rollverhalten.
* Abprallball: Verliert beim Abprallen an normalen Banden keine Geschwindigkeit.
* Bremsball: Kommt schneller zum Stillstand.
* Abrissball: Zerstört Holzkisten bei Berührung.
* Magnetball: Zieht nahe Ressourcen an.
* Schwimmball: Kann über Wasser rollen.

Weitere mögliche Balltypen sind Geisterball, Goldball und Gummiball.

Implementiere diese erst, wenn geeignete Golfbahnen ihren eigenständigen Nutzen bestätigen.

Jeder Ball muss eine verständliche Eigenschaft besitzen, die das tatsächliche Spielen verändert.

Verhindere Endlossimulationen, unkontrollierte Beschleunigung und unlösbare Zustände.

## 9. Verbindliche Regeln für Itemdesign

Überprüfe sämtliche bisher implementierten Gegenstände.

Ordne sie einer der folgenden Entscheidungen zu:

* Behalten.
* Vereinfachen.
* In ein Statistik-Item umwandeln.
* Grundlegend überarbeiten.
* Entfernen.

Folgende Designs sind grundsätzlich zu vermeiden:

* Effekte mit schwer verständlichen Mindestgeschwindigkeiten.
* Verschachtelte Aktivierungsbedingungen.
* Gegenstände, die ausschließlich mit einem bestimmten anderen Item funktionieren.
* Unklare Änderungen von Rollwiderstand, Masse oder Reibung.
* Mehrere nahezu identische Gegenstände.
* Effekte, die der Spieler während des Spielens kaum bemerkt.

Jeder Gegenstand soll sich in einem kurzen Satz erklären lassen.

Numerische Werte sind erlaubt und erwünscht, wenn sie verständliche Statistiken betreffen.

Interne technische Schwellenwerte sind zulässig, dürfen jedoch keine komplizierten Regeln darstellen, die der Spieler kennen oder auswendig lernen muss.

Synergien sollen durch natürliche Wechselwirkungen entstehen und nicht durch hartcodierte Abhängigkeiten zwischen einzelnen Gegenständen.

## 10. Golfbahnen überarbeiten

Die Golfbahnen sollen unterschiedliche Ausrüstungen attraktiv machen.

Verwende dafür geeignete Kombinationen aus:

* Energiekugeln.
* Münzen.
* Bumpern.
* Zerstörbaren Kisten.
* Explosiven Fässern.
* Schaltern und Toren.
* Wasser.
* Rampen.
* Magneten.
* Portalen.
* Schatzkammern.
* Förderbändern.

Implementiere zunächst nur die Umgebungselemente, die bereits vorhandene oder unmittelbar geplante Fähigkeiten sinnvoll unterstützen.

Jede Testbahn muss mehrere interessante Lösungswege besitzen.

Beispielsweise:

* Ein Abprallball sammelt Ressourcen durch lange Ballwege.
* Ein Schwimmball nutzt eine Wasserabkürzung.
* Ein Abrissball öffnet einen neuen Weg durch Kisten.
* Eine Sprungfeder ermöglicht den Zugang zu einer Schatzkammer.
* Der Bremshandschuh ermöglicht präzise Manöver.

Keine reguläre Bahn darf ein bestimmtes Item zwingend voraussetzen.

Der direkte Weg zum Loch bleibt möglich, soll jedoch nicht immer die wirtschaftlich oder strategisch attraktivste Lösung sein.

## 11. Aufwertungen

Aufwertungen sollen bekannte Eigenschaften verständlich verbessern.

Beispiele:

* Zusatzakku: +2 → +4 → +6 Energiekapazität.
* Glücksklee: +3 → +6 → +9 Glück.
* Magnet: Zunehmender Sammelradius.
* Nachbrenner: Zunehmende Schubstärke.
* Rettungsring: Eine → zwei → drei Rettungen.

Die Werte sind vorläufig.

Aufwertungen sollen möglichst keine neuen Aktivierungsbedingungen hinzufügen.

Zeige ihre tatsächlichen Auswirkungen im Statistikfenster und in der Kaufvorschau an.

## 12. Ausrüstung und Bedienung

Behalte freie Ausrüstungskombinationen bei.

Untersuche als mögliche spätere Erweiterung:

* Ein Ballmodul.
* Bis zu drei gleichzeitig ausgerüstete aktive Fähigkeiten.
* Mehrere passive Gegenstände.

Führe keine neue verbindliche Inventarbegrenzung ohne nachvollziehbaren spielerischen Vorteil ein.

Das Gameplay-HUD zeigt nur unmittelbar relevante Informationen:

* Aktuelle Energie und Kapazität.
* Aktive Fähigkeiten und ihre Kosten.
* Verfügbare Schläge.
* Münzen.
* Notwendige Bahnziele.

Detaillierte passive Statistiken gehören in das separate Statistikfenster.

## 13. Entwicklungsreihenfolge

### SIM-001 – Universal Energy

Universelle Energiekugeln implementieren und bisherige komplizierte Energiequellen ersetzen.

### SIM-002 – Stat System

Zentrales Statistiksystem, Modifikatoren, Contentvalidierung und automatisierte Tests implementieren.

### SIM-003 – Item Rework

Alle bestehenden Items überprüfen und einen kleinen, verständlichen Itempool herstellen.

### SIM-004 – Stat UI

Statistikfenster, Aufschlüsselung und Kaufvorschauen implementieren.

### SIM-005 – Course Rework

Drei repräsentative Testbahnen mit alternativen Lösungswegen und Ressourcen überarbeiten.

### SIM-006 – Quality & Playtest

Gameplay, Balancing, Benutzeroberfläche, Speicherstände, Eingaben und Performance überprüfen.

Erstelle einen vollständigen spielbaren Release zur persönlichen Abnahme.

## 14. Qualitätssicherung

Ergänze insbesondere Tests für:

* Universelle Energieerzeugung.
* Einmaliges Einsammeln von Energiekugeln.
* Energiekapazität und Ressourcenverbrauch.
* Statistikberechnung.
* Kombination mehrerer Modifikatoren.
* Rundung und Grenzwerte.
* Kaufvorschauen ohne Zustandsveränderung.
* Korrekte Werte nach Verkauf und Ausrüstungswechsel.
* Glück und Itemangebote.
* Speicherstände und Migration.
* Verhinderung doppelter Belohnungen.
* Reproduzierbare Ballphysik.
* Unterschiedliche Lösungswege.
* Bestehende Gameplay-Regressionen.

Erhalte die bisherige mobile Performance und die deterministische Simulation.

Behaupte keine erfolgreichen Gerätetests, die nicht tatsächlich durchgeführt wurden.

## 15. Abnahmekriterien

Der Meilenstein ist erfolgreich, wenn:

* Jeder Ball Energie auf dieselbe grundlegende Weise sammelt.
* Das Energiesystem ohne ausführliche Erklärung verständlich ist.
* Jeder angebotene Gegenstand einen nachvollziehbaren eigenständigen Nutzen besitzt.
* Passive Werte im Statistikfenster sichtbar sind.
* Die Herkunft jedes Statistikwertes nachvollziehbar ist.
* Ausrüstungsänderungen vorab verglichen werden können.
* Unterschiedliche Balltypen unterschiedliche attraktive Wege eröffnen.
* Der Spieler über kreative Einsatzmöglichkeiten nachdenkt und nicht über komplizierte Itembedingungen.
* Ein vollständiger spielbarer Testrelease verfügbar ist.

## 16. Releases und Dokumentation

Befolge die bestehenden Repository-Regeln.

* README bei jeder Änderung aktualisieren.
* CHANGELOG pflegen.
* GDD, Architektur, Roadmap und Content Guide entsprechend überarbeiten.
* Alte widersprüchliche Designvorgaben als ersetzt kennzeichnen.
* Nach jedem abgeschlossenen spielbaren Entwicklungsabschnitt einen GitHub-Release erstellen.
* Unsignierte ARM64-LiveContainer-IPA bereitstellen.
* Windows-ZIP, Xogot-ZIP und SHA-256-Prüfsummen bereitstellen.
* Downloadlinks überprüfen.
* Bestehende stabile Releases erhalten.
* Keine kostenpflichtigen Dienste ohne Freigabe nutzen.

## 17. Autonomie

Analysiere den bestehenden Quellcode und setze diesen Auftrag eigenständig um.

Triff gewöhnliche technische Entscheidungen selbstständig. Halte die Architektur modular und die Token-Nutzung effizient.

Vermeide unnötige Refactorings und große Mengen ungetesteter neuer Inhalte.

Arbeite SIM-001 bis SIM-006 ab und liefere einen vollständigen spielbaren Teststand.

Beginne anschließend nicht automatisch mit der umfangreichen Contentproduktion. Warte zunächst die persönliche Gameplay-Abnahme ab.

Das wichtigste Ziel dieses Meilensteins ist ein verständliches, kreatives und unterhaltsames Kernspiel.

---

Speichere diesen Entwicklungsauftrag vollständig unter docs/GAMEPLAY_REWORK.md. Aktualisiere die Roadmap entsprechend und kennzeichne widersprüchliche frühere Designvorgaben als überholt. Bereite die anschließende Umsetzung im Zielmodus vor.
