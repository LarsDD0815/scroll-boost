// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import AppKit

enum MenuBarIcon {
    // Small monochrome version of the app icon. As a template it adapts to light and dark.
    static func make() -> NSImage {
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
}
