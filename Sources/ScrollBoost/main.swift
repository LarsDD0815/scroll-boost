// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import AppKit

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    app.run()
}
