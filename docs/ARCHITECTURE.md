# Aufbau

| Ordner | Inhalt |
| --- | --- |
| `Sources/ScrollBoostCore` | Logik ohne Oberfläche: Faktoren, Einstellungen, Speichern, Skalieren, Links |
| `Sources/ScrollBoost` | App: Menüleiste, Fenster, Ansichten, Abfangen der Scroll-Ereignisse |
| `Tests/ScrollBoostCoreTests` | Automatische Tests der Logik |
| `Resources` | Info.plist, Symbol, Lizenz, Datenschutz |
| `scripts` | Bauen, Installieren, Veröffentlichen |

## Ablauf eines Scroll-Ereignisses

`EventTap` erhält das Ereignis, prüft mit `ScrollScaler.isContinuous`, ob es vom Trackpad
kommt, fragt `Settings.factor(for:)` nach dem Faktor der vordersten App und lässt
`ScrollScaler.scale` die Wegstrecken multiplizieren.

## Regeln

- Neue Logik kommt nach `ScrollBoostCore` und bekommt einen Test.
- Schlüssel in `SettingsStore` und die Bundle-ID `de.lars.scrollboost` nicht ändern,
  sonst verlieren Nutzer Einstellungen oder Berechtigung.
- Die App baut keine Netzwerkverbindungen auf. Wer das ändert, muss `Datenschutz.txt` anpassen.

## Nicht automatisch getestet

Oberfläche, Berechtigung und das Abfangen echter Ereignisse. Vor jeder Version von Hand prüfen
(Liste in [RELEASING.md](RELEASING.md)).
