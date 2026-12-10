// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import SwiftUI

/// Explains why Scroll Boost is not working yet and leads to the right setting.
struct PermissionNotice: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Scroll Boost is not working yet because “\(permissionName)” access is missing.")
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
            Text("Please open System Settings and switch on “Scroll Boost”.")
                .fixedSize(horizontal: false, vertical: true)
            Button("Open System Settings") {
                let pane = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
                if let url = URL(string: pane) { NSWorkspace.shared.open(url) }
            }
            Text("This access is needed to receive your scroll gestures and speed them up.")
                .font(.caption).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // macOS 27 renamed "Accessibility" in the privacy settings.
    private var permissionName: String {
        if #available(macOS 27, *) { return "Device Control and Data Access" }
        return "Accessibility"
    }
}
