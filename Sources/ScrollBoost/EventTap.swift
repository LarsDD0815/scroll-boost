// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import AppKit
import ScrollBoostCore

/// Intercepts scroll events system-wide and scales them.
/// Runs on the main thread. No events are stored or sent anywhere.
@MainActor
final class EventTap {
    private let factor: (String?) -> Double
    private var port: CFMachPort?
    private var source: CFRunLoopSource?
    // Cached because the tap has to be fast on every event.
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

    /// Starts the tap unless it is already running. Requires the accessibility permission.
    func start() {
        guard port == nil else { return }
        let callback: CGEventTapCallBack = { _, type, event, info in
            if let info {
                let tap = Unmanaged<EventTap>.fromOpaque(info).takeUnretainedValue()
                // The source is attached to the main run loop, so the callback arrives there.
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

    /// Called periodically: restarts a tap that macOS disabled or that died, e.g. after
    /// login before the session was ready, or while the app was throttled in the background.
    func ensureRunning() {
        guard let port else { start(); return }
        if CGEvent.tapIsEnabled(tap: port) { return }
        CGEvent.tapEnable(tap: port, enable: true)
        if !CGEvent.tapIsEnabled(tap: port) {
            stop()
            start()
        }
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
        // macOS disables slow taps; re-enable in that case.
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let port { CGEvent.tapEnable(tap: port, enable: true) }
            return
        }
        guard type == .scrollWheel, ScrollScaler.isContinuous(event) else { return }
        let value = factor(frontmost)
        if value != Factor.neutral { ScrollScaler.scale(event, by: value) }
    }
}
