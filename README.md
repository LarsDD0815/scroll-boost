<p align="center">
  <img src="Resources/icon.png" width="128" alt="Scroll Boost app icon">
</p>

<h1 align="center">Scroll Boost</h1>

<p align="center">
  <b>Trackpad scrolling too slow on your Mac? Make it as fast as you want, per app.</b><br>
  A tiny, free and open source macOS menu bar app. No network access, no tracking.
</p>

<p align="center">
  <a href="https://github.com/LarsDD0815/scroll-boost/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/LarsDD0815/scroll-boost?label=download&color=blue"></a>
  <a href="https://github.com/LarsDD0815/scroll-boost/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/LarsDD0815/scroll-boost/actions/workflows/ci.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="License: Apache 2.0" src="https://img.shields.io/badge/license-Apache%202.0-green"></a>
  <img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-lightgrey">
  <img alt="Apple Silicon and Intel" src="https://img.shields.io/badge/Apple%20Silicon%20%2B%20Intel-universal-lightgrey">
</p>

<!-- TODO: add a screenshot or GIF of the settings window, e.g. docs/images/screenshot.png -->
<!-- <p align="center"><img src="docs/images/screenshot.png" width="420" alt="Scroll Boost settings window"></p> -->

## The problem

Scrolling long lists, big photo libraries (Photos), timelines or huge documents with the Mac trackpad
means swiping again and again. macOS has a scrolling speed slider (System Settings → Accessibility →
Pointer Control → Trackpad Options), but its range is limited, it applies to every app the same way and
cannot be tuned per app. Scroll Boost multiplies the scroll distance on top of that, so one swipe goes as far as you like.

## Features

- **Faster trackpad and Magic Mouse scrolling**, from 1× (normal) up to a multiple of it
- **One speed for all apps, plus individual speeds per app**, e.g. fast in Photos, normal in your editor
- **Mouse wheels stay untouched**: notched wheels keep their precise steps
- **Lives in the menu bar** (can be hidden), optional launch at login
- **Native and tiny**: Swift and SwiftUI, universal binary for Apple Silicon and Intel
- **Private by design**: no network connections, no data collected, open source

## Install

1. Download the latest `ScrollBoost-x.y.z.dmg` from the [**Releases** page](https://github.com/LarsDD0815/scroll-boost/releases/latest).
2. Drag *Scroll Boost* to *Applications* and start it.
3. Grant the permission when asked (see below) and set your speed. 1.0× is normal scrolling.

Requires macOS 13 Ventura or later.

> **First launch: "Apple cannot check this app for malicious software"**
> Releases are signed ad-hoc and not notarized, because notarization requires a paid Apple Developer account.
> Right-click the app, choose **Open**, then **Open** again. Alternatively allow it under
> *System Settings → Privacy & Security*. You can check your download against `SHA256SUMS.txt`
> on the release page, or build it yourself from source (below).
> Because of the ad-hoc signature, macOS may ask for the permission again after an update.

## Privacy and trust

- **No network access.** The app makes no connections at all. Read the [privacy statement](Resources/Privacy.txt) and the source to verify.
- **Open source.** Everything is in this repository under the [Apache License 2.0](LICENSE). Releases are built by [GitHub Actions](.github/workflows/release.yml) from the tagged source, not on a private machine.
- **Why the Accessibility permission?** macOS requires it for any app that modifies scroll events
  (called "Device Control and Data Access" since macOS 27). Scroll Boost uses it only to scale scroll
  distances. Keystrokes and clicks are not read, and nothing is stored.
- Your settings (speeds, per-app list) stay on your Mac in the standard preferences.

## How it works

An event tap sees each scroll event before apps do. If it comes from a trackpad or Magic Mouse (continuous scrolling),
the scroll distance is multiplied by the factor for the frontmost app. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## FAQ

**Is it really free?** Yes. Free to use, also commercially, and open source.

**Does it work with the Photos app, Safari, Finder, Xcode, ...?** It works system-wide, and you can set a different speed per app.

**It stopped working after an update.** Remove Scroll Boost in *System Settings → Privacy & Security → Accessibility*, add it again and restart the app.

**How do I uninstall it?** Quit the app, delete it from *Applications* and remove it from the Accessibility list.

**Doesn't macOS already have a scrolling speed setting?** Yes: *System Settings → Accessibility → Pointer Control → Trackpad Options → Scrolling speed*. Try that first. Scroll Boost is for when its maximum is still too slow for you, or when you want different speeds in different apps. It works on top of that setting. (The *Tracking speed* slider is a different thing: it only moves the pointer.)

## Build from source

```bash
swift test                 # run the tests
scripts/install.sh         # build and install (needs Xcode and an Apple Development certificate)
SIGN_IDENTITY="-" scripts/build.sh   # build "build/Scroll Boost.app" with an ad-hoc signature
```

## Contributing

Issues and pull requests are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md). Maintainers: [docs/RELEASING.md](docs/RELEASING.md). History: [CHANGELOG.md](CHANGELOG.md).

## License

Copyright © 2026 Lars Scherr. Licensed under the [Apache License 2.0](LICENSE).
You may use, modify and redistribute Scroll Boost, including commercially. If you redistribute it or a
modified version, you must keep the copyright notice and the [NOTICE](NOTICE) file and state your changes.

<sub>Keywords: macOS scroll speed, faster trackpad scrolling, Magic Mouse scroll speed, per-app scroll speed, menu bar app, scrolling too slow in Photos.</sub>
