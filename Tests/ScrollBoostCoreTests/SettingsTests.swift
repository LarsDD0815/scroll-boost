// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import Testing
@testable import ScrollBoostCore

@Suite struct SettingsTests {
    private var settings: Settings {
        Settings(rules: [AppRule(id: "a", name: "A", factor: 1), AppRule(id: "b", name: "B", factor: 4)],
                 globalFactor: 3, enabled: true, hideIcon: false)
    }

    @Test func ruleOverridesGlobalFactor() {
        #expect(settings.factor(for: "b") == 4)
    }

    @Test func neutralRuleAlsoOverridesGlobalFactor() {
        #expect(settings.factor(for: "a") == 1)
    }

    @Test func otherAppsUseGlobalFactor() {
        #expect(settings.factor(for: "x") == 3)
        #expect(settings.factor(for: nil) == 3)
    }

    @Test func disabledMeansUnchanged() {
        var settings = settings
        settings.enabled = false
        #expect(settings.factor(for: "b") == Factor.neutral)
        #expect(settings.factor(for: "x") == Factor.neutral)
    }

    @Test func addingSameAppTwiceKeepsOneRule() {
        var settings = settings
        settings.addRule(id: "c", name: "C")
        settings.addRule(id: "c", name: "C")
        #expect(settings.rules.filter { $0.id == "c" }.count == 1)
        #expect(settings.factor(for: "c") == Factor.newRule)
    }

    @Test func removingRuleFallsBackToGlobalFactor() {
        var settings = settings
        settings.removeRule(id: "b")
        #expect(settings.factor(for: "b") == 3)
    }
}
