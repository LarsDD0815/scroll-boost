import Foundation

/// Der Beschleunigungsfaktor: 1,0 bedeutet unverändertes Scrollen.
public enum Factor {
    public static let neutral = 1.0
    public static let range = 0.5...8.0
    /// Startwert für eine neu hinzugefügte Ausnahme.
    public static let newRule = 2.5

    /// Begrenzt auf den erlaubten Bereich und rundet auf eine Nachkommastelle.
    public static func normalized(_ value: Double) -> Double {
        guard value.isFinite else { return neutral }
        let clamped = min(max(value, range.lowerBound), range.upperBound)
        return (clamped * 10).rounded() / 10
    }

    /// Anzeige in deutscher Schreibweise, z. B. „2,5×“.
    public static func label(_ value: Double) -> String {
        String(format: "%.1f×", value).replacingOccurrences(of: ".", with: ",")
    }
}
