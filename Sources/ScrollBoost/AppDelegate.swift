// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import AppKit
import Combine
import SwiftUI

// AppKit instead of `MenuBarExtra`: the icon can be hidden without quitting the app.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = AppModel()
    private var statusItem: NSStatusItem!
    private let popover = NSPopover()
    private var settingsWindow: NSWindow?
    private var aboutWindow: NSWindow?
    private var observer: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = MenuBarIcon.make()
        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePopover)
        statusItem.isVisible = !model.settings.hideIcon
        popover.behavior = .transient

        observer = model.$settings.map(\.hideIcon).removeDuplicates().dropFirst()
            .receive(on: RunLoop.main)
            .sink { [weak self] hide in
                MainActor.assumeIsolated { self?.setIconHidden(hide) }
            }
        model.start()
        showSettingsOnFirstLaunch()
    }

    // Reopening the running app shows the settings.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettings()
        return false
    }

    // A menu bar app is easy to miss, so show the window once.
    private func showSettingsOnFirstLaunch() {
        let key = "hasLaunchedBefore"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)
        showSettings()
    }

    private func setIconHidden(_ hide: Bool) {
        let fromPopover = popover.isShown
        if hide { popover.performClose(nil) }
        statusItem.isVisible = !hide
        // When hiding from within the popover, keep the settings open as a window.
        if hide && fromPopover { showSettings() }
    }

    private func makeSettingsController() -> NSViewController {
        let view = SettingsView(model: model) { [weak self] in self?.showAbout() }
        let controller = NSHostingController(rootView: view)
        controller.sizingOptions = .preferredContentSize
        return controller
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.contentViewController = makeSettingsController()
            NSApp.activate(ignoringOtherApps: true)   // otherwise tooltips do not appear
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    private func showSettings() {
        if settingsWindow == nil {
            settingsWindow = makeWindow(title: "Scroll Boost", controller: makeSettingsController())
        }
        present(settingsWindow)
    }

    private func showAbout() {
        popover.performClose(nil)
        if aboutWindow == nil {
            let controller = NSHostingController(rootView: AboutView(links: model.links))
            controller.sizingOptions = .preferredContentSize
            aboutWindow = makeWindow(title: "About Scroll Boost", controller: controller)
        }
        present(aboutWindow)
    }

    private func makeWindow(title: String, controller: NSViewController) -> NSWindow {
        let window = NSWindow(contentViewController: controller)
        window.title = title
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()
        return window
    }

    private func present(_ window: NSWindow?) {
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
