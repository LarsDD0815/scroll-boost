// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import CoreGraphics
import Testing
@testable import ScrollBoostCore

@Suite struct ScrollScalerTests {
    private func event(vertical: Int32, horizontal: Int32) throws -> CGEvent {
        try #require(CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 2,
                             wheel1: vertical, wheel2: horizontal, wheel3: 0))
    }

    private func points(_ event: CGEvent) -> [Int64] {
        [event.getIntegerValueField(.scrollWheelEventPointDeltaAxis1),
         event.getIntegerValueField(.scrollWheelEventPointDeltaAxis2)]
    }

    @Test func scalesBothAxesAndKeepsDirection() throws {
        let event = try event(vertical: -20, horizontal: 8)
        ScrollScaler.scale(event, by: 2.5)
        #expect(points(event) == [-50, 20])
    }

    @Test func scalesFixedPointValues() throws {
        let event = try event(vertical: -20, horizontal: 0)
        let before = event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1)
        ScrollScaler.scale(event, by: 2.5)
        #expect(abs(event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1) - before * 2.5) < 0.001)
    }

    @Test func tinyMovementsDoNotVanishWhenSlowingDown() throws {
        let event = try event(vertical: 1, horizontal: -1)
        ScrollScaler.scale(event, by: 0.5)
        #expect(points(event) == [1, -1])
    }

    @Test func momentumPhaseStaysUntouched() throws {
        let event = try event(vertical: 10, horizontal: 0)
        event.setIntegerValueField(.scrollWheelEventMomentumPhase, value: 2)
        ScrollScaler.scale(event, by: 3)
        #expect(event.getIntegerValueField(.scrollWheelEventMomentumPhase) == 2)
    }

    @Test func recognisesContinuousScrolling() throws {
        let event = try event(vertical: 10, horizontal: 0)
        event.setIntegerValueField(.scrollWheelEventIsContinuous, value: 1)
        #expect(ScrollScaler.isContinuous(event))
        event.setIntegerValueField(.scrollWheelEventIsContinuous, value: 0)
        #expect(!ScrollScaler.isContinuous(event))
    }
}
