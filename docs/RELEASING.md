# Releasing

Releases are built automatically by GitHub Actions (`.github/workflows/release.yml`).

## Every release

1. Increase `CFBundleShortVersionString` and `CFBundleVersion` in `Resources/Info.plist`
   and update `CHANGELOG.md`.
2. Check by hand: scrolling with and without a per-app speed, a notched mouse wheel is unaffected,
   revoking and granting the permission works, "Launch at login" and "Show in menu bar".
3. Merge to `main`. The workflow notices the new version, runs the tests, builds a universal
   (Apple Silicon and Intel) app, creates the tag `vX.Y.Z` and a GitHub release with
   `ScrollBoost-X.Y.Z.dmg`, `ScrollBoost-X.Y.Z.zip`, `SHA256SUMS.txt` and generated release notes.

Alternatively push a tag yourself: `git tag vX.Y.Z && git push origin vX.Y.Z`
(the tag must match the version in `Info.plist`). The workflow also runs from the Actions tab.

Release notes are generated from merged pull requests and grouped by label
(`feature`, `bug`, `documentation`, `chore`; configuration in `.github/release.yml`).
Label pull requests accordingly, or use `skip-changelog` to leave one out.

## Signing

The CI build is signed **ad-hoc** because there is no Apple Developer account. Gatekeeper therefore
asks for confirmation on first launch (explained in the README and in every release), and macOS may
ask for the Accessibility permission again after an update.

To change that, join the Apple Developer Program, create a *Developer ID Application* certificate and
run `scripts/release.sh` locally (signs and notarizes). Doing it in CI would require adding the
certificate and notarization credentials as GitHub secrets; nothing like that is stored in the repository.

## Homebrew (optional)

`scripts/release.sh` also produces `dist/scroll-boost.rb`. Put it in a public repository
`LarsDD0815/homebrew-tap` under `Casks/` and users can run
`brew install --cask LarsDD0815/tap/scroll-boost`.
