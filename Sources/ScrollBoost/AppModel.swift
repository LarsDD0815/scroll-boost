import AppKit
import ScrollBoostCore
import ServiceManagement

/// Zustand der App; verbindet Einstellungen, Berechtigung und Scroll-Abfang.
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
    private lazy var eventTap = EventTap { [unowned self] bundleID in
        settings.factor(for: bundleID)
    }

    init(store: SettingsStore = SettingsStore()) {
        self.store = store
        settings = store.load()
    }

    func start() {
        // Zeigt beim ersten Mal den Systemdialog zur Berechtigung.
        // Der Schlüssel entspricht `kAXTrustedCheckOptionPrompt`.
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        checkPermission()
        // Erkennt eine später erteilte oder entzogene Berechtigung ohne Neustart.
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
            loginError = "Autostart ließ sich nicht ändern: \(error.localizedDescription)"
        }
        loginItem = SMAppService.mainApp.status == .enabled
    }
}
