import CoreGraphics

/// Multipliziert die Wegstrecken eines Scroll-Ereignisses.
public enum ScrollScaler {
    private static let axes: [(line: CGEventField, fixed: CGEventField, point: CGEventField)] = [
        (.scrollWheelEventDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1, .scrollWheelEventPointDeltaAxis1),
        (.scrollWheelEventDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2, .scrollWheelEventPointDeltaAxis2),
    ]

    /// Nur stufenloses Scrollen (Trackpad, Magic Mouse), keine Mausräder mit Rasterung.
    public static func isContinuous(_ event: CGEvent) -> Bool {
        event.getIntegerValueField(.scrollWheelEventIsContinuous) == 1
    }

    /// Skaliert alle Wegstrecken im selben Verhältnis. Die Phasenfelder bleiben
    /// unangetastet; weil auch die Nachlauf-Ereignisse skaliert werden, wächst
    /// der Nachlauf mit.
    public static func scale(_ event: CGEvent, by factor: Double) {
        // Erst alles lesen: Das Setzen von `line` überschreibt intern `fixed` und `point`.
        let originals = axes.map {
            (line: event.getIntegerValueField($0.line),
             fixed: event.getDoubleValueField($0.fixed),
             point: event.getIntegerValueField($0.point))
        }
        // Von null weg runden, damit kleine Bewegungen nicht verschwinden.
        func scaled(_ value: Int64) -> Int64 {
            Int64((Double(value) * factor).rounded(.awayFromZero))
        }
        for (axis, original) in zip(axes, originals) {
            event.setIntegerValueField(axis.line, value: scaled(original.line))
        }
        for (axis, original) in zip(axes, originals) {
            event.setDoubleValueField(axis.fixed, value: original.fixed * factor)
            event.setIntegerValueField(axis.point, value: scaled(original.point))
        }
    }
}
