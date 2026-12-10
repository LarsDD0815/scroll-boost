// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import ScrollBoostCore
import SwiftUI

struct AboutView: View {
    let links: ProductLinks

    var body: some View {
        VStack(spacing: 12) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 80, height: 80)
                .accessibilityHidden(true)
            VStack(spacing: 2) {
                Text("Scroll Boost").font(.title2.weight(.semibold))
                Text("Version \(appVersion)").font(.caption).foregroundStyle(.secondary)
            }
            Text("Faster scrolling with your trackpad and Magic Mouse. Free and open source.")
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Label("No data collection, no network connections.", systemImage: "lock.shield")
                .font(.caption).foregroundStyle(.secondary)

            Divider()

            HStack(spacing: 14) {
                if let website = links.website { Link("Source code", destination: website) }
                if let support = links.support { Link("Help & Feedback", destination: support) }
                Button("Privacy") { openDocument("Privacy") }
                Button("License") { openDocument("License") }
                Button("Notice") { openDocument("NOTICE") }
            }
            .buttonStyle(.link)
            .font(.caption)

            Text(Bundle.main.object(forInfoDictionaryKey: "NSHumanReadableCopyright") as? String ?? "")
                .font(.caption2).foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(width: 340)
    }

    private func openDocument(_ name: String) {
        if let url = Bundle.main.url(forResource: name, withExtension: "txt") {
            NSWorkspace.shared.open(url)
        }
    }
}
