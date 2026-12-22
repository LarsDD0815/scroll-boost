// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import AppKit
import ScrollBoostCore
import ServiceManagement

/// App state; connects settings, permission and the event tap.
@MainActor
final class AppModel: ObservableObject {
    @Published var settings: Settings {
        didSet { store.save(settings) }
    }
    @Published var trusted = false
    @Published private(set) var loginItem = SMAppService.mainApp.status == .enabled
    @Published private(set) var loginError: String?

    let links = ProductLinks(info: Bundle.main.infoDictionary ?? [:])

    private let store: SettingsStore
    // Held for the lifetime of the app. Without it macOS may throttle (App Nap) a menu bar
    // app that shows no window and no icon, and then disables the scroll event tap.
    private var activity: NSObjectProtocol?
    private lazy var eventTap = EventTap { [unowned self] bundleID in
        settings.factor(for: bundleID)
    }

    init(store: SettingsStore = SettingsStore()) {
        self.store = store
        settings = store.load()
    }

    func start() {
        activity = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiatedAllowingIdleSystemSleep, .latencyCritical],
            reason: "Scroll Boost processes scroll events")
        ProcessInfo.processInfo.disableAutomaticTermination("Scroll Boost must keep running")
        ProcessInfo.processInfo.disableSuddenTermination()
        // Shows the system permission dialog the first time.
        // The key equals `kAXTrustedCheckOptionPrompt`.
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        checkPermission()
        // Picks up a permission granted or revoked later, without a restart.
        let timer = Timer(timeInterval: 2, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.checkPermission() }
        }
        RunLoop.main.add(timer, forMode: .common)
    }

    private func checkPermission() {
        let now = AXIsProcessTrusted()
        if now != trusted { trusted = now }
        if now { eventTap.start() } else { eventTap.stop() }
    }

    func chooseApp() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.application]
        guard panel.runModal() == .OK, let url = panel.url,
              let id = Bundle(url: url)?.bundleIdentifier else { return }
        let name = FileManager.default.displayName(atPath: url.path)
            .replacingOccurrences(of: ".app", with: "")
        settings.addRule(id: id, name: name)
    }

    func setLoginItem(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            loginError = nil
        } catch {
            loginError = "Could not change the login item: \(error.localizedDescription)"
        }
        loginItem = SMAppService.mainApp.status == .enabled
    }
}
