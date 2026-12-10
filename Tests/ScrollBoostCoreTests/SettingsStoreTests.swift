// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import Foundation
import Testing
@testable import ScrollBoostCore

@Suite struct SettingsStoreTests {
    /// Runs the test with its own empty storage and cleans up afterwards.
    private func withDefaults(_ body: (UserDefaults) throws -> Void) throws {
        let name = "ScrollBoostTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        try body(defaults)
    }

    @Test func emptyStoreGivesDefaults() throws {
        try withDefaults { #expect(SettingsStore(defaults: $0).load() == .defaults) }
    }

    @Test func savedSettingsComeBack() throws {
        try withDefaults { defaults in
            let settings = Settings(rules: [AppRule(id: "a", name: "A", factor: 4.2)],
                                    globalFactor: 1.5, enabled: false, hideIcon: true)
            SettingsStore(defaults: defaults).save(settings)
            #expect(SettingsStore(defaults: defaults).load() == settings)
        }
    }

    @Test func removingAllRulesIsRemembered() throws {
        try withDefaults { defaults in
            var settings = Settings.defaults
            settings.rules = []
            SettingsStore(defaults: defaults).save(settings)
            #expect(SettingsStore(defaults: defaults).load().rules.isEmpty)
        }
    }

    @Test func damagedDataFallsBackToDefaults() throws {
        try withDefaults { defaults in
            defaults.set(Data("broken".utf8), forKey: "rules")
            #expect(SettingsStore(defaults: defaults).load().rules == Settings.defaults.rules)
        }
    }

    @Test func outOfRangeValuesAreCorrected() throws {
        try withDefaults { defaults in
            defaults.set(500.0, forKey: "globalFactor")
            #expect(SettingsStore(defaults: defaults).load().globalFactor == Factor.range.upperBound)
        }
    }
}
