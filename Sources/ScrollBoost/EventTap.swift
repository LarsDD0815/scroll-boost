import AppKit
import ScrollBoostCore

/// Fängt Scroll-Ereignisse systemweit ab und skaliert sie.
/// Läuft auf dem Haupt-Thread. Es werden keine Ereignisse gespeichert oder weitergegeben.
@MainActor
final class EventTap {
    private let factor: (String?) -> Double
    private var port: CFMachPort?
    private var source: CFRunLoopSource?
    // Zwischengespeichert, weil der Abfang bei jedem Ereignis schnell sein muss.
    private var frontmost = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
    private var observer: NSObjectProtocol?

    init(factor: @escaping (String?) -> Double) {
        self.factor = factor
        observer = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            let id = app?.bundleIdentifier
            MainActor.assumeIsolated { self?.frontmost = id }
        }
    }

    /// Startet den Abfang, falls er noch nicht läuft. Braucht die Bedienungshilfen-Berechtigung.
    func start() {
        guard port == nil else { return }
        let callback: CGEventTapCallBack = { _, type, event, info in
            if let info {
                let tap = Unmanaged<EventTap>.fromOpaque(info).takeUnretainedValue()
                // Die Quelle hängt an der Haupt-Runloop, der Aufruf kommt also dort an.
                nonisolated(unsafe) let event = event
                MainActor.assumeIsolated { tap.handle(type, event) }
            }
            return Unmanaged.passUnretained(event)
        }
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: CGEventMask(1 << CGEventType.scrollWheel.rawValue),
            callback: callback, userInfo: Unmanaged.passUnretained(self).toOpaque())
        else { return }
        self.port = port
        source = CFMachPortCreateRunLoopSource(nil, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
    }

    func stop() {
        guard let port else { return }
        CGEvent.tapEnable(tap: port, enable: false)
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        CFMachPortInvalidate(port)
        self.port = nil
        source = nil
    }

    private func handle(_ type: CGEventType, _ event: CGEvent) {
        // macOS schaltet langsame Abfänge ab; dann wieder einschalten.
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let port { CGEvent.tapEnable(tap: port, enable: true) }
            return
        }
        guard type == .scrollWheel, ScrollScaler.isContinuous(event) else { return }
        let value = factor(frontmost)
        if value != Factor.neutral { ScrollScaler.scale(event, by: value) }
    }
}
