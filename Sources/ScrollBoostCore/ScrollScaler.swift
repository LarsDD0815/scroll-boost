// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import CoreGraphics

/// Multiplies the distances of a scroll event.
public enum ScrollScaler {
    private static let axes: [(line: CGEventField, fixed: CGEventField, point: CGEventField)] = [
        (.scrollWheelEventDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1, .scrollWheelEventPointDeltaAxis1),
        (.scrollWheelEventDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2, .scrollWheelEventPointDeltaAxis2),
    ]

    /// True for continuous scrolling (trackpad, Magic Mouse), false for notched mouse wheels.
    public static func isContinuous(_ event: CGEvent) -> Bool {
        event.getIntegerValueField(.scrollWheelEventIsContinuous) == 1
    }

    /// Scales all distances by the same ratio. The phase fields stay untouched;
    /// because momentum events are scaled too, momentum grows accordingly.
    public static func scale(_ event: CGEvent, by factor: Double) {
        // Read everything first: setting `line` internally overwrites `fixed` and `point`.
        let originals = axes.map {
            (line: event.getIntegerValueField($0.line),
             fixed: event.getDoubleValueField($0.fixed),
             point: event.getIntegerValueField($0.point))
        }
        // Round away from zero so that tiny movements do not vanish.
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
