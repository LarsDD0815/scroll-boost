import ScrollBoostCore
import SwiftUI

/// Slider with a subtle label at the neutral value 1.0×. The label sits well
/// below the track so the thumb never covers it.
struct FactorSlider: View {
    @Binding var factor: Double
    private let thumbInset: CGFloat = 10   // half the width of the slider thumb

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

/// Row with name, slider and current value.
struct FactorRow: View {
    let title: String
    @Binding var factor: Double

    var body: some View {
        HStack(spacing: 10) {
            Text(title).lineLimit(1)
                .frame(width: 90, alignment: .leading)
            FactorSlider(factor: $factor)
                .accessibilityLabel("Speed for \(title)")
                .accessibilityValue(Factor.label(factor))
            Text(Factor.label(factor))
                .monospacedDigit().foregroundStyle(.secondary)
                .frame(width: 36, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
    }
}

/// Grouped box as in macOS System Settings.
struct Card<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) { content }
            .background(Color.primary.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// Row with a title on the left and a switch on the right.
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

/// Donation button. Dimmed until a donation link is configured.
struct CoffeeButton: View {
    let url: URL?

    var body: some View {
        Button {
            if let url { NSWorkspace.shared.open(url) }
        } label: {
            Label("Buy me a coffee", systemImage: "cup.and.saucer.fill")
                .font(.body.weight(.semibold))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(Color(red: 1, green: 0.87, blue: 0), in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .disabled(url == nil)
        .opacity(url == nil ? 0.6 : 1)
        .help(url == nil ? "The donation link is not set up yet" : "Scroll Boost is free. Thanks for your support!")
    }
}

var appVersion: String {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
}
