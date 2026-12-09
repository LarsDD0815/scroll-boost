<img src="app/icon.png" width="128" alt="Scroll-Boost-Symbol">

# Scroll Boost

Kleine macOS-Menüleisten-App, die das Scrollen mit Trackpad und Magic Mouse beschleunigt:
ein Faktor für alle Apps, dazu Ausnahmen pro App.

## Bauen

Benötigt Xcode und ein Apple-Development-Zertifikat (damit die erteilte Berechtigung
auch bei neuen Versionen erhalten bleibt).

```bash
app/build.sh
cp -R "app/build/Scroll Boost.app" ~/Applications/
```

Beim ersten Start unter „Datenschutz & Sicherheit“ den Zugriff erlauben
(macOS 27: „Gerätesteuerung und Datenzugriff“, früher „Bedienungshilfen“).

## Inhalt

- `app/` – die Menüleisten-App
- `main.swift` – der ursprüngliche Kommandozeilen-Prototyp
- `de.lars.trackpad-scroll-boost.plist` – LaunchAgent-Vorlage für den Prototyp
