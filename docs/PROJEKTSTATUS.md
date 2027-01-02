# Tee & Tide · Hafengrün · 02.01.2027

Gemeinsame Übergabe für die Entwicklung. [Roadmap und Historie](ROADMAP.md) · [Erkundungsprobe](BUILD81.md)

- **Festgelegt:** Erkundung mit begrenztem Blick, 2.5D-Pixelmix und getrennte Teststände. Erst stabilisieren, Änderungen für größere IPA-Tests bündeln. Clubwirtschaft als B71 ist überholt.
- **Umgesetzt** · B81 ab build80-ballphysik (edbb605). Getrennte Kontaktregeln, fester Radius, Steg und kurze Zielspur. Eigene Daten aim81-profile.v1 und graphics81.v4 ohne Übernahme.
- **Auslieferung** · B69 bleibt Latest. B81 ist ein unsignierter LiveContainer-Test. Die B80-Geräterückmeldung zu Flug, Rollen, Steg und Zielspur bleibt bis zur erneuten Geräteprüfung offen.
- **Abnahme** · Bis B69 persönlich bestätigt. Felix hat die feste Perspektive von B71 verworfen. B72–76 ohne Gesamtfreigabe. B74 Kamera und Eingabe weitgehend bestätigt. Ziellinie, Zoom, Kamera und Eingaben in B77 positiv getestet. B78 wartet auf Geräteabnahme.
- **Idee:** Steg bei Seed 7029 für Material-, Krabben-, Klang- und HUD-Vergleich nach Kamerafreigabe.

## Offene Regression aus B69

B69-Meldungen zu Überdeckung, Überrollen und kurzer Zielhilfe gegen B73 prüfen. Seed 7029, Wedge 0,93 über die Wand, Putt ab x=39 bei y=16,9 und 17,1. Flug und Kantenkontakt unterscheiden, sichtbares Vorschauende dokumentieren. Kein Durchrollen am Boden im bisherigen Vergleich belegt. Offen bis Geräteabgleich.

## Heute · B80

[Geräteprüfung](BUILD81.md) auf 7029 und 7061. Die Wasserstrafe gilt ab B79. Beide Rückwege mit dem Putter sowie Vorschau und tatsächlichen Kontakt vergleichen. Kamera und Zoom besonders unter dem Steg prüfen.

## Vergleich · B78

1. Kamera auf iPhone und iPad nach BUILD78 prüfen. Ziel, nächste Gefahr, Schatten und Landung müssen lesbar bleiben. Profilwechsel ohne Übernahme von Testdaten. Median und p95 erfassen.
2. Am Steg hinter die Wand drehen. Krabbe und HP müssen verdeckt sein. Nach Westen mit allen Schlägern Wasser treffen. Vorschauende und tatsächlichen Kontakt vergleichen, Rücksetzung ohne Zusatzkosten prüfen. Auffällige Kurven und Einlochen mit Startpunkt und Kraft festhalten.
3. Muschelabstecher und Rückweg auf 7029 und 7061 ohne Hilfen spielen. Mindestens zwei Ausdauerpunkte müssen übrig bleiben.

## Übergaben

- Management führt B80 als Test bis zum persönlichen Urteil und hält die Clubplanung zurück.
- Lead Game Designer prüft die umgesetzte Wegwahl anhand der Restenergie beider Routen.
- Grafik prüft Verdeckung und Linienende anhand der Gerätebilder. Vor Serienproduktion Stegprobe abnehmen lassen.
- Codex prüft nach Gerätefeedback nur abweichende Fälle. Referenzdaten 7029 und 7061 stimmen für je 280 Messpunkte in den ersten sieben Spalten laut BUILD74 überein.
