import Foundation

/// Ausnahme für eine einzelne App.
public struct AppRule: Codable, Identifiable, Equatable, Sendable {
    /// Bundle-ID der App, z. B. `com.apple.Photos`.
    public var id: String
    public var name: String
    public var factor: Double

    public init(id: String, name: String, factor: Double) {
        self.id = id
        self.name = name
        self.factor = factor
    }
}

/// Alle Einstellungen des Nutzers.
public struct Settings: Equatable, Sendable {
    public var rules: [AppRule]
    public var globalFactor: Double
    public var enabled: Bool
    public var hideIcon: Bool

    public static let defaults = Settings(
        rules: [AppRule(id: "com.apple.Photos", name: "Fotos", factor: Factor.newRule)],
        globalFactor: Factor.neutral,
        enabled: true,
        hideIcon: false
    )

    public init(rules: [AppRule], globalFactor: Double, enabled: Bool, hideIcon: Bool) {
        self.rules = rules
        self.globalFactor = globalFactor
        self.enabled = enabled
        self.hideIcon = hideIcon
    }

    /// Der wirksame Faktor für die vorderste App. Eine Ausnahme hat Vorrang
    /// vor dem Wert für alle Apps.
    public func factor(for bundleID: String?) -> Double {
        guard enabled else { return Factor.neutral }
        return rules.first { $0.id == bundleID }?.factor ?? globalFactor
    }

    public mutating func addRule(id: String, name: String) {
        guard !rules.contains(where: { $0.id == id }) else { return }
        rules.append(AppRule(id: id, name: name, factor: Factor.newRule))
    }

    public mutating func removeRule(id: String) {
        rules.removeAll { $0.id == id }
    }
}
