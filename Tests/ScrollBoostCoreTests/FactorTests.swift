// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import Testing
@testable import ScrollBoostCore

@Suite struct FactorTests {
    @Test(arguments: [(2.46, 2.5), (0.1, 0.5), (99, 8.0), (1.0, 1.0)])
    func normalizesIntoRange(input: Double, expected: Double) {
        #expect(Factor.normalized(input) == expected)
    }

    @Test func invalidNumbersBecomeNeutral() {
        #expect(Factor.normalized(.nan) == Factor.neutral)
        #expect(Factor.normalized(.infinity) == Factor.neutral)
    }

    @Test func labelShowsOneDecimal() {
        #expect(Factor.label(2.5) == "2.5×")
        #expect(Factor.label(1) == "1.0×")
    }
}
