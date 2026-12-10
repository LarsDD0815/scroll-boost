// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import Foundation

/// Persists the settings in `UserDefaults`.
/// The keys must not change, otherwise users lose their settings on update.
public struct SettingsStore {
    private enum Key {
        static let rules = "rules"
        static let globalFactor = "globalFactor"
        static let enabled = "enabled"
        static let hideIcon = "hideIcon"
    }

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// Loads the settings. Missing or damaged values are replaced by defaults.
    public func load() -> Settings {
        var settings = Settings.defaults
        if let data = defaults.data(forKey: Key.rules),
           let rules = try? JSONDecoder().decode([AppRule].self, from: data) {
            settings.rules = rules.map { rule in
                var rule = rule
                rule.factor = Factor.normalized(rule.factor)
                return rule
            }
        }
        if let value = defaults.object(forKey: Key.globalFactor) as? Double {
            settings.globalFactor = Factor.normalized(value)
        }
        if let value = defaults.object(forKey: Key.enabled) as? Bool {
            settings.enabled = value
        }
        settings.hideIcon = defaults.bool(forKey: Key.hideIcon)
        return settings
    }

    public func save(_ settings: Settings) {
        defaults.set(try? JSONEncoder().encode(settings.rules), forKey: Key.rules)
        defaults.set(settings.globalFactor, forKey: Key.globalFactor)
        defaults.set(settings.enabled, forKey: Key.enabled)
        defaults.set(settings.hideIcon, forKey: Key.hideIcon)
    }
}
