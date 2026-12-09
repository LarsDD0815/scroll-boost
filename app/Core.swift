import AppKit
import ApplicationServices
import ServiceManagement
import SwiftUI

struct AppRule: Codable, Identifiable, Equatable {
    var id: String        // Bundle-ID
    var name: String
    var factor: Double
}

// Alle Deltas zuerst lesen, dann schreiben: Das Setzen von DeltaAxis überschreibt
// intern die Pixel- und Festkommawerte, deshalb kommt es zuerst.
// Die Phasenfelder bleiben unangetastet. Auch die Nachlauf-Events (Momentum) werden
// skaliert, der Nachlauf wird also im selben Verhältnis weiter bzw. kürzer.
func scale(_ event: CGEvent, by factor: Double) {
    let axes: [(line: CGEventField, fixed: CGEventField, point: CGEventField)] = [
        (.scrollWheelEventDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1, .scrollWheelEventPointDeltaAxis1),
        (.scrollWheelEventDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2, .scrollWheelEventPointDeltaAxis2),
    ]
    let originals = axes.map {
        (line: event.getIntegerValueField($0.line),
         fixed: event.getDoubleValueField($0.fixed),
         point: event.getIntegerValueField($0.point))
    }
    // Von Null weg runden, damit kleine Bewegungen nicht verschwinden.
    func scaled(_ v: Int64) -> Int64 { Int64((Double(v) * factor).rounded(.awayFromZero)) }

    for (axis, o) in zip(axes, originals) {
        event.setIntegerValueField(axis.line, value: scaled(o.line))
    }
    for (axis, o) in zip(axes, originals) {
        event.setDoubleValueField(axis.fixed, value: o.fixed * factor)
        event.setIntegerValueField(axis.point, value: scaled(o.point))
    }
}

final class Model: ObservableObject {
    static let shared = Model()

    @Published var rules: [AppRule] { didSet { save() } }
    @Published var globalFactor: Double { didSet { UserDefaults.standard.set(globalFactor, forKey: "globalFactor") } }
    @Published var enabled: Bool { didSet { UserDefaults.standard.set(enabled, forKey: "enabled") } }
    @Published var hideIcon: Bool { didSet { UserDefaults.standard.set(hideIcon, forKey: "hideIcon") } }
    @Published var trusted = false
    @Published var loginItem = SMAppService.mainApp.status == .enabled
    @Published var loginError: String?

    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var frontmost = NSWorkspace.shared.frontmostApplication?.bundleIdentifier

    private init() {
        let d = UserDefaults.standard
        if let data = d.data(forKey: "rules"), let saved = try? JSONDecoder().decode([AppRule].self, from: data) {
            rules = saved
        } else {
            rules = [AppRule(id: "com.apple.Photos", name: "Fotos", factor: 2.5)]
        }
        enabled = d.object(forKey: "enabled") as? Bool ?? true
        globalFactor = d.object(forKey: "globalFactor") as? Double ?? 1
        hideIcon = d.bool(forKey: "hideIcon")
    }

    private func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(rules), forKey: "rules")
    }

    func start() {
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            self?.frontmost = app?.bundleIdentifier
        }
        let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary)
        checkPermission()
        // Erkennt eine später erteilte (oder entzogene) Berechtigung ohne Neustart.
        let timer = Timer(timeInterval: 2, repeats: true) { [weak self] _ in self?.checkPermission() }
        RunLoop.main.add(timer, forMode: .common)
    }

    private func checkPermission() {
        let now = AXIsProcessTrusted()
        if now != trusted { trusted = now }
        if now && tap == nil { createTap() }
        if !now { removeTap() }
    }

    private func createTap() {
        let callback: CGEventTapCallBack = { _, type, event, info in
            Unmanaged<Model>.fromOpaque(info!).takeUnretainedValue().handle(type, event)
            return Unmanaged.passUnretained(event)
        }
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: CGEventMask(1 << CGEventType.scrollWheel.rawValue),
            callback: callback, userInfo: Unmanaged.passUnretained(self).toOpaque())
        else { return }
        tap = port
        source = CFMachPortCreateRunLoopSource(nil, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        stopOldCommandLineTool()
    }

    private func removeTap() {
        guard let port = tap else { return }
        CGEvent.tapEnable(tap: port, enable: false)
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        CFMachPortInvalidate(port)
        tap = nil
        source = nil
    }

    // Läuft das frühere Terminal-Tool noch, würden sich beide Faktoren multiplizieren.
    private func stopOldCommandLineTool() {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/pkill")
        p.arguments = ["-f", "trackpad-scroll-boost/trackpad-scroll-boost"]
        try? p.run()
    }

    private func handle(_ type: CGEventType, _ event: CGEvent) {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return
        }
        guard enabled, type == .scrollWheel,
              event.getIntegerValueField(.scrollWheelEventIsContinuous) == 1
        else { return }
        let factor = factor(for: frontmost)
        if factor != 1 { scale(event, by: factor) }
    }

    // Ein eigener Wert der App hat Vorrang vor dem Wert für alle Apps.
    func factor(for bundleID: String?) -> Double {
        rules.first { $0.id == bundleID }?.factor ?? globalFactor
    }

    func add(id: String, name: String) {
        guard !rules.contains(where: { $0.id == id }) else { return }
        rules.append(AppRule(id: id, name: name, factor: 2.5))
    }

    func chooseApp() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.application]
        guard panel.runModal() == .OK, let url = panel.url, let id = Bundle(url: url)?.bundleIdentifier else { return }
        add(id: id, name: FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: ""))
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

// Regler mit dezenter Beschriftung beim Normalwert 1,0×. Sie steht mit Abstand
// unter der Spur, damit der Reglerknopf sie nie verdeckt.
struct FactorSlider: View {
    @Binding var factor: Double
    private let range = 0.5...8.0
    private let thumbInset: CGFloat = 10   // halbe Breite des Reglerknopfs

    var body: some View {
        Slider(value: Binding(get: { factor }, set: { factor = ($0 * 10).rounded() / 10 }), in: range)
            .padding(.vertical, 16)
            .overlay(alignment: .bottom) {
                GeometryReader { geo in
                    let share = (1 - range.lowerBound) / (range.upperBound - range.lowerBound)
                    Text("1×")
                        .font(.system(size: 9, weight: factor == 1 ? .semibold : .regular))
                        .foregroundStyle(factor == 1 ? Color.accentColor : Color.secondary)
                        .fixedSize()
                        .position(x: thumbInset + share * (geo.size.width - 2 * thumbInset), y: geo.size.height / 2)
                }
                .frame(height: 10)
                .allowsHitTesting(false)
            }
    }
}

// Gruppierter Kasten wie in den macOS-Einstellungen.
struct Card<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) { content }
            .background(Color.primary.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// Zeile mit Text links und Schalter rechts.
struct SwitchRow: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.mini)
        }
        .padding(.horizontal, 12)
        .frame(height: 34)
    }
}

struct SettingsView: View {
    @ObservedObject var model: Model
    @State private var selection: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !model.trusted {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Scroll Boost funktioniert noch nicht, weil der Zugriff „\(permissionName)“ fehlt.")
                        .font(.headline)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Bitte öffne die Einstellungen und schalte „Scroll Boost“ ein.")
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Einstellungen öffnen") {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
                    }
                    Text("Der Zugriff wird gebraucht, um deine Scrollbewegungen zu empfangen und zu beschleunigen.")
                        .font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Divider()
            }

            Card { factorRow("Alle Apps", $model.globalFactor) }

            Text("Ausnahmen für einzelne Apps")
                .font(.caption).foregroundStyle(.secondary)
                .padding(.leading, 12)
                .padding(.bottom, -6)

            appList

            Card {
                SwitchRow(title: "Scroll Boost aktiv", isOn: $model.enabled)
                Divider().padding(.horizontal, 12)
                SwitchRow(title: "Beim Anmelden starten",
                          isOn: Binding(get: { model.loginItem }, set: { model.setLoginItem($0) }))
                Divider().padding(.horizontal, 12)
                SwitchRow(title: "Nicht in der Menüleiste anzeigen", isOn: $model.hideIcon)
            }

            if model.hideIcon {
                Text("Die App läuft im Hintergrund weiter. Um die Einstellungen zu öffnen, starte „Scroll Boost“ einfach noch einmal.")
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let error = model.loginError {
                Text(error).font(.caption).foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 8) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 32, height: 32)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Scroll Boost \(version)").font(.caption.weight(.semibold))
                    Link("GitHub ↗", destination: URL(string: "https://github.com/LarsDD0815/scroll-boost")!)
                        .font(.caption)
                        .help("Quellcode auf GitHub öffnen")
                }
                Spacer()
                Button("Beenden") { NSApp.terminate(nil) }
            }
        }
        .padding(16)
        .frame(width: 380)
    }

    // App-Liste mit +/− darunter, wie in den Systemeinstellungen.
    private var appList: some View {
        Card {
            ForEach($model.rules) { $rule in
                let id = rule.id
                factorRow(rule.name, $rule.factor)
                .contentShape(Rectangle())
                .background(selection == id ? Color.accentColor.opacity(0.22) : Color.clear)
                .onTapGesture { selection = selection == id ? nil : id }
                .contextMenu { Button("Entfernen") { remove(id) } }

                Divider().padding(.horizontal, 12)
            }

            HStack(spacing: 4) {
                Menu {
                    ForEach(runningApps(), id: \.bundleIdentifier) { app in
                        Button(app.localizedName ?? app.bundleIdentifier!) {
                            model.add(id: app.bundleIdentifier!, name: app.localizedName ?? app.bundleIdentifier!)
                        }
                    }
                    Divider()
                    Button("Andere App wählen …") { model.chooseApp() }
                } label: {
                    Image(systemName: "plus").frame(width: 22, height: 20)
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .help("App hinzufügen")

                Divider().frame(height: 14)

                Button {
                    if let selection { remove(selection) }
                } label: {
                    Image(systemName: "minus").frame(width: 22, height: 20).contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .disabled(selection == nil)
                .help(selection == nil ? "Zum Entfernen zuerst eine App anklicken" : "Ausgewählte App entfernen")

                Spacer()
            }
            .padding(.horizontal, 8)
            .frame(height: 30)
        }
    }

    private func factorRow(_ title: String, _ factor: Binding<Double>) -> some View {
        HStack(spacing: 10) {
            Text(title).lineLimit(1)
                .frame(width: 90, alignment: .leading)
            FactorSlider(factor: factor)
            Text(String(format: "%.1f×", factor.wrappedValue).replacingOccurrences(of: ".", with: ","))
                .monospacedDigit().foregroundStyle(.secondary)
                .frame(width: 36, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
    }

    private func remove(_ id: String) {
        model.rules.removeAll { $0.id == id }
        if selection == id { selection = nil }
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    // macOS 27 hat „Bedienungshilfen“ in den Datenschutz-Einstellungen umbenannt.
    private var permissionName: String {
        if #available(macOS 27, *) { return "Gerätesteuerung und Datenzugriff" }
        return "Bedienungshilfen"
    }

    private func runningApps() -> [NSRunningApplication] {
        NSWorkspace.shared.runningApplications
            .filter { app in
                app.activationPolicy == .regular && app.bundleIdentifier != nil
                    && !model.rules.contains { $0.id == app.bundleIdentifier }
            }
            .sorted { ($0.localizedName ?? "") < ($1.localizedName ?? "") }
    }
}
