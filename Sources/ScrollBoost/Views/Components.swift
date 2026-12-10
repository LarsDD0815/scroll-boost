import ScrollBoostCore
import SwiftUI

/// Regler mit dezenter Beschriftung beim Normalwert 1,0×. Sie steht mit Abstand
/// unter der Spur, damit der Reglerknopf sie nie verdeckt.
struct FactorSlider: View {
    @Binding var factor: Double
    private let thumbInset: CGFloat = 10   // halbe Breite des Reglerknopfs

    var body: some View {
        Slider(value: Binding(get: { factor }, set: { factor = Factor.normalized($0) }), in: Factor.range)
            .padding(.vertical, 16)
            .overlay(alignment: .bottom) {
                GeometryReader { geo in
                    let range = Factor.range
                    let share = (Factor.neutral - range.lowerBound) / (range.upperBound - range.lowerBound)
                    let isNeutral = factor == Factor.neutral
                    Text("1×")
                        .font(.system(size: 9, weight: isNeutral ? .semibold : .regular))
                        .foregroundStyle(isNeutral ? Color.accentColor : Color.secondary)
                        .fixedSize()
                        .position(x: thumbInset + share * (geo.size.width - 2 * thumbInset), y: geo.size.height / 2)
                }
                .frame(height: 10)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
    }
}

/// Zeile mit Name, Regler und aktuellem Wert.
struct FactorRow: View {
    let title: String
    @Binding var factor: Double

    var body: some View {
        HStack(spacing: 10) {
            Text(title).lineLimit(1)
                .frame(width: 90, alignment: .leading)
            FactorSlider(factor: $factor)
                .accessibilityLabel("Faktor für \(title)")
                .accessibilityValue(Factor.label(factor))
            Text(Factor.label(factor))
                .monospacedDigit().foregroundStyle(.secondary)
                .frame(width: 36, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
    }
}

/// Gruppierter Kasten wie in den macOS-Einstellungen.
struct Card<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) { content }
            .background(Color.primary.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// Zeile mit Text links und Schalter rechts.
struct SwitchRow: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.mini)
        }
        .padding(.horizontal, 12)
        .frame(height: 34)
    }
}

/// Knopf zum Spenden. Ohne eingerichtete Adresse ist er ausgegraut.
struct CoffeeButton: View {
    let url: URL?

    var body: some View {
        Button {
            if let url { NSWorkspace.shared.open(url) }
        } label: {
            Label("Kaffee spendieren", systemImage: "cup.and.saucer.fill")
        }
        .disabled(url == nil)
        .help(url == nil ? "Spenden-Link ist noch nicht eingerichtet" : "Scroll Boost ist kostenlos. Danke für deine Unterstützung!")
    }
}

var appVersion: String {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
}
