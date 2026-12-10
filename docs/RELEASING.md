# Veröffentlichen

## Einmalig einrichten

1. **Apple Developer Program** beitreten (ca. 99 € pro Jahr). Ohne das warnt macOS
   jeden Nutzer, dass die App nicht geprüft werden kann.
2. In Xcode unter *Settings → Accounts → Manage Certificates* ein Zertifikat
   **Developer ID Application** anlegen.
3. Auf account.apple.com ein app-spezifisches Passwort erzeugen und für die
   Notarisierung speichern (das Passwort wird abgefragt, nicht in Dateien geschrieben):
   `xcrun notarytool store-credentials scrollboost --apple-id DEINE-APPLE-ID --team-id DEINE-TEAM-ID`
4. Zwei **öffentliche** GitHub-Repos anlegen. Der Quellcode bleibt privat.
   - `scroll-boost-releases`: nur die fertigen ZIP-Dateien und eine kurze Beschreibung
   - `homebrew-tap`: der Ordner `Casks/` mit `scroll-boost.rb`
5. Ein Konto bei buymeacoffee.com anlegen.
6. In `Resources/Info.plist` `SBDonateURL`, `SBSupportURL` und optional `SBWebsiteURL` eintragen.
7. `Resources/Lizenz.txt` prüfen (lassen) und das Wort ENTWURF entfernen.

## Jede neue Version

1. In `Resources/Info.plist` `CFBundleShortVersionString` und `CFBundleVersion` erhöhen,
   `CHANGELOG.md` ergänzen.
2. Von Hand prüfen:
   - Scrollen wird in einer App mit Ausnahme und in einer ohne richtig beschleunigt
   - Mausrad bleibt unverändert
   - Berechtigung entziehen und wieder erteilen funktioniert ohne Neustart
   - „Beim Anmelden starten“ und „Nicht in der Menüleiste anzeigen“
3. `scripts/release.sh`
4. In `scroll-boost-releases` ein Release `vX.Y.Z` anlegen und die ZIP aus `dist/` anhängen.
5. `dist/scroll-boost.rb` nach `homebrew-tap/Casks/` kopieren.

## So installieren Nutzer

```bash
brew install --cask LarsDD0815/tap/scroll-boost
```

Updates kommen mit `brew upgrade`.
