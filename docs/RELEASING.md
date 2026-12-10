# Releasing

## One-time setup

1. Join the **Apple Developer Program** (about €99 per year). Without it, macOS warns
   every user that the app cannot be verified.
2. In Xcode under *Settings → Accounts → Manage Certificates*, create a
   **Developer ID Application** certificate.
3. Create an app-specific password on account.apple.com and store it for notarization
   (you are prompted for it, it is not written to any file):
   `xcrun notarytool store-credentials scrollboost --apple-id YOUR-APPLE-ID --team-id YOUR-TEAM-ID`
4. Create two **public** GitHub repositories. The source code stays private.
   - `scroll-boost-releases`: only the finished ZIP files and a short description
   - `homebrew-tap`: a `Casks/` folder containing `scroll-boost.rb`
5. Create an account on buymeacoffee.com.
6. Fill in `SBDonateURL`, `SBSupportURL` and optionally `SBWebsiteURL` in `Resources/Info.plist`.
7. Have `Resources/License.txt` reviewed and remove the word DRAFT.

## Every release

1. Increase `CFBundleShortVersionString` and `CFBundleVersion` in `Resources/Info.plist`
   and update `CHANGELOG.md`.
2. Check by hand:
   - Scrolling is sped up correctly in an app with its own speed and in one without
   - A notched mouse wheel is unaffected
   - Revoking and granting the permission works without a restart
   - "Launch at login" and "Show in menu bar"
3. Run `scripts/release.sh`.
4. In `scroll-boost-releases`, create a release `vX.Y.Z` and attach the ZIP from `dist/`.
5. Copy `dist/scroll-boost.rb` to `homebrew-tap/Casks/`.

## How users install it

```bash
brew install --cask LarsDD0815/tap/scroll-boost
```

Updates arrive with `brew upgrade`.
