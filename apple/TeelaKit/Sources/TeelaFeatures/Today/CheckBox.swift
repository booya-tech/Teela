//
//  CheckBox.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/29/26.
//

import SwiftUI
import TeelaCore
import TeelaDesignSystem

/// The 22pt box is the drawn size; the tap target is 44. The difference is padded on and then
/// removed from layout, so the hit area can exceed the visual without moving anything.
struct Checkbox: View {
    let state: TaskState
    let action: () -> Void

    // Scales with the title beside it — a fixed 22pt box against 1.55× text looks broken.
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 22
    @ScaledMetric(relativeTo: .body) private var stroke: CGFloat = 1.5
    @ScaledMetric(relativeTo: .body) private var tick: CGFloat = 11

    private var slop: CGFloat { max(0, (Layout.minTapTarget - side) / 2) }

    var body: some View {
        Button(action: action) {
            shape
                .frame(width: side, height: side)
                .padding(slop)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(-slop)
        .accessibilityLabel(label)
        .accessibilityAddTraits(state == .done ? [.isButton, .isSelected] : .isButton)
    }

    @ViewBuilder
    private var shape: some View {
        switch state {
        case .open:
            Circle().strokeBorder(Color.system.border.hairline, lineWidth: stroke)
        case .missed:
            Circle().strokeBorder(Color.system.destructive, lineWidth: stroke)
        case .done:
            Circle()
                .fill(Color.system.accent)
                .overlay {
                    Image(systemName: "checkmark")
                        .font(.system(size: tick, weight: .bold))
                        .foregroundStyle(Color.system.onAccent)
                }
        }
    }

    private var label: String {
        switch state {
        case .open:   "Not done"
        case .done:   "Done"
        case .missed: "Missed"
        }
    }
}
