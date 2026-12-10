<img src="Resources/icon.png" width="128" alt="Scroll-Boost-Symbol">

# Scroll Boost

macOS-Menüleisten-App, die das Scrollen mit Trackpad und Magic Mouse beschleunigt:
ein Faktor für alle Apps, dazu Ausnahmen pro App. Kostenlos, Quellcode nicht öffentlich.

Läuft ab macOS 13.

## Benutzen

1. App starten. Beim ersten Mal öffnet sich das Einstellungsfenster.
2. Den Zugriff „Bedienungshilfen“ erlauben (macOS 27: „Gerätesteuerung und Datenzugriff“).
3. Faktor einstellen. 1,0× ist normales Scrollen.

## Entwickeln

```bash
swift test
```

```bash
scripts/install.sh
```

Benötigt Xcode und ein Apple-Development-Zertifikat.

## Mehr

- [Aufbau des Codes](docs/ARCHITECTURE.md)
- [Veröffentlichen und Homebrew](docs/RELEASING.md)
- [Änderungen](CHANGELOG.md)
- [Datenschutz](Resources/Datenschutz.txt) · [Lizenz](Resources/Lizenz.txt)
