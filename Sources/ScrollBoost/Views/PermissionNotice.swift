import SwiftUI

/// Erklärt, warum Scroll Boost noch nicht arbeitet, und führt zur passenden Einstellung.
struct PermissionNotice: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Scroll Boost funktioniert noch nicht, weil der Zugriff „\(permissionName)“ fehlt.")
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
            Text("Bitte öffne die Einstellungen und schalte „Scroll Boost“ ein.")
                .fixedSize(horizontal: false, vertical: true)
            Button("Einstellungen öffnen") {
                let pane = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
                if let url = URL(string: pane) { NSWorkspace.shared.open(url) }
            }
            Text("Der Zugriff wird gebraucht, um deine Scrollbewegungen zu empfangen und zu beschleunigen.")
                .font(.caption).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // macOS 27 hat „Bedienungshilfen“ in den Datenschutz-Einstellungen umbenannt.
    private var permissionName: String {
        if #available(macOS 27, *) { return "Gerätesteuerung und Datenzugriff" }
        return "Bedienungshilfen"
    }
}
