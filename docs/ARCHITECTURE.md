# Architecture

| Folder | Contents |
| --- | --- |
| `Sources/ScrollBoostCore` | Logic without UI: factors, settings, persistence, scaling, links |
| `Sources/ScrollBoost` | App: menu bar, windows, views, event tap |
| `Tests/ScrollBoostCoreTests` | Automated tests of the logic |
| `Resources` | Info.plist, icon, privacy text (LICENSE and NOTICE in the root are copied into the app) |
| `scripts` | Build, install, release |

## Life of a scroll event

`EventTap` receives the event, checks with `ScrollScaler.isContinuous` whether it comes from a
trackpad, asks `Settings.factor(for:)` for the factor of the frontmost app and lets
`ScrollScaler.scale` multiply the distances.

## Rules

- New logic goes into `ScrollBoostCore` and gets a test.
- Do not change the keys in `SettingsStore` or the bundle ID `de.lars.scrollboost`,
  otherwise users lose their settings or permission.
- The app makes no network connections. Whoever changes that must update `Privacy.txt`.

## Not covered by automated tests

UI, permission handling and tapping real events. Check them by hand before every release
(list in [RELEASING.md](RELEASING.md)).

## Continuous integration and releases

`.github/workflows/ci.yml` runs the tests and builds the app for every pull request and every push
to `main`. `.github/workflows/release.yml` publishes a release (see [RELEASING.md](RELEASING.md)).
