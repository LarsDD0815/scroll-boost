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
            Text("Schnelleres Scrollen mit Trackpad und Magic Mouse. Kostenlos. Wenn dir die App hilft, freue ich mich über einen Kaffee.")
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            CoffeeButton(url: links.donate)
                .controlSize(.large)

            Label("Keine Datensammlung, keine Netzwerkverbindungen.", systemImage: "lock.shield")
                .font(.caption).foregroundStyle(.secondary)

            Divider()

            HStack(spacing: 14) {
                if let website = links.website { Link("Website", destination: website) }
                if let support = links.support { Link("Hilfe & Feedback", destination: support) }
                Button("Datenschutz") { openDocument("Datenschutz") }
                Button("Lizenz") { openDocument("Lizenz") }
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
