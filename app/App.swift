import AppKit
import Combine
import SwiftUI

// AppKit statt MenuBarExtra: So lässt sich das Symbol ausblenden, ohne dass die App endet.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let popover = NSPopover()
    private var window: NSWindow?
    private var observer: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let model = Model.shared
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = menuBarImage()
        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePopover)
        statusItem.isVisible = !model.hideIcon
        popover.behavior = .transient

        observer = model.$hideIcon.dropFirst().receive(on: RunLoop.main).sink { [weak self] hide in
            guard let self else { return }
            let fromPopover = self.popover.isShown
            if hide { self.popover.performClose(nil) }
            self.statusItem.isVisible = !hide
            // Beim Ausblenden aus dem Popover bleiben die Einstellungen als Fenster offen.
            if hide && fromPopover { self.showWindow() }
        }
        model.start()
    }

    // Das App-Symbol in klein und einfarbig. Als Vorlage passt es sich hell/dunkel an.
    private func menuBarImage() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.set()
            for (x, tip) in [(3.0, 3.5), (10.0, 1.5)] as [(CGFloat, CGFloat)] {
                let finger = NSBezierPath()
                finger.move(to: NSPoint(x: x, y: tip + 7.5))
                finger.line(to: NSPoint(x: x, y: tip + 2.5))
                finger.appendArc(withCenter: NSPoint(x: x + 2.5, y: tip + 2.5), radius: 2.5, startAngle: 180, endAngle: 360)
                finger.line(to: NSPoint(x: x + 5, y: tip + 7.5))
                finger.close()
                finger.fill()
                NSRect(x: x, y: tip + 8.5, width: 5, height: 2).fill()
                NSRect(x: x, y: tip + 11.5, width: 5, height: 1).fill()
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "Scroll Boost"
        return image
    }

    // Erneutes Öffnen der laufenden App zeigt die Einstellungen.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showWindow()
        return false
    }

    private func makeController() -> NSViewController {
        let controller = NSHostingController(rootView: SettingsView(model: Model.shared))
        controller.sizingOptions = .preferredContentSize
        return controller
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.contentViewController = makeController()
            NSApp.activate(ignoringOtherApps: true)   // sonst erscheinen keine Tooltips
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    private func showWindow() {
        if window == nil {
            let w = NSWindow(contentViewController: makeController())
            w.title = "Scroll Boost"
            w.styleMask = [.titled, .closable]
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

@main
struct ScrollBoostMain {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}
