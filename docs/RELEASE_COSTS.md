# Entwicklungskosten

Die kostenlose Konfiguration läuft ausschließlich in einem öffentlichen GitHub-Repository auf Standard-Runnern. Die technische Prüfung verwendet Linux, Windows und macOS. GitHub berechnet für Standard-Runner in öffentlichen Repositories keine Minuten. Größere Runner sind kostenpflichtig. Artefakte werden drei Tage aufbewahrt. Gebührenpflichtige Runner, externe Speicherdienste und kostenpflichtige Zusatzkontingente sind nicht eingeplant. Godot Standard erfordert keine Engine-Aktivierung. Persönliche Codex-Kontingente gelten weiterhin.

| Weg | Einmalig | Laufend | Kosten eines zusätzlichen Builds |
|---|---:|---:|---:|
| Öffentliche Standard-Actions und Godot | 0 | 0 für Runner | 0 Runner-Minutenentgelt |
| Xogot Lite auf vorhandenem Gerät | 0 | 0 für kleine Projekte innerhalb des Lite-Umfangs | 0 |
| TestFlight, später nach Freigabe | keine separate Setupgebühr | Apple Developer Program regulär 99 USD pro Mitgliedsjahr oder lokaler Preis | keine separate Apple-Buildgebühr |
| Xcode Cloud | Mitgliedschaft und Einrichtung | Mitgliedschaft umfasst 25 Compute-Stunden/Monat, größere Pläne möglich | Tarif und Verbrauch |
| Codemagic, Unity Build Automation | hier nicht gebucht | Tarif-/Kontingentabhängigkeit | hier kein Verbrauch |
| Fastlane | freie Automatisierungssoftware | Wartung und Buildhost | abhängig vom Host |

Quellen: [GitHub Actions](https://docs.github.com/en/billing/concepts/product-billing/github-actions), [Apple](https://developer.apple.com/programs/whats-included/), [Xcode Cloud](https://developer.apple.com/xcode-cloud/), [Xogot Lite](https://blog.xogot.com/make-games-anywhere-introducing-godot-for-iphone-and-xogot-lite/), [Godot-Lizenz](https://godotengine.org/license/).
