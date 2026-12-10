// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import Foundation

/// A speed rule for a single app.
public struct AppRule: Codable, Identifiable, Equatable, Sendable {
    /// Bundle identifier of the app, e.g. `com.apple.Photos`.
    public var id: String
    public var name: String
    public var factor: Double

    public init(id: String, name: String, factor: Double) {
        self.id = id
        self.name = name
        self.factor = factor
    }
}

/// All user settings.
public struct Settings: Equatable, Sendable {
    public var rules: [AppRule]
    public var globalFactor: Double
    public var enabled: Bool
    public var hideIcon: Bool

    public static let defaults = Settings(
        rules: [AppRule(id: "com.apple.Photos", name: "Photos", factor: Factor.newRule)],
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

    /// The effective factor for the frontmost app. An app rule takes precedence
    /// over the value for all apps.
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
