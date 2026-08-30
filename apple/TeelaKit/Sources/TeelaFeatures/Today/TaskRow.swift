//
//  TaskRow.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/29/26.
//

import SwiftUI
import TeelaCore
import TeelaDesignSystem

/// One task, 58pt at the default text size — but the 58 is an *outcome* of the type stack plus
/// 11pt padding, never a fixed frame. At the AX1 ceiling the same row measures about 77, and a
/// fixed height would clip it.
///
/// Draws no background and no divider: spent rows sit on `bg/field` and ahead rows on
/// `bg/raised`, and dividers live *between* rows. Both belong to the card.
public struct TaskRow: View {
    private let row: TodayBoard.Row
    private let onToggle: () -> Void
    private let onOpen: () -> Void

    // Deliberately unscaled, unlike the checkbox. Line height already grows with the text —
    // the copy stack goes 36 to about 55 at the AX1 ceiling — so scaling padding on top of
    // that double-counts the breathing room. Scaling the side inset is worse still: it
    // narrows the title column exactly when the text is largest, causing the wrapping it was
    // meant to relieve. This also matches `Spacing`, whose tokens are all plain constants.
    private let checkGap: CGFloat = 13
    private let copyGap: CGFloat = 3
    private let sideInset: CGFloat = 16
    private let topInset: CGFloat = 11

    public init(
        row: TodayBoard.Row,
        onToggle: @escaping () -> Void,
        onOpen: @escaping () -> Void
    ) {
        self.row = row
        self.onToggle = onToggle
        self.onOpen = onOpen
    }

    public var body: some View {
        HStack(alignment: .center, spacing: checkGap) {
            Checkbox(state: row.state, action: onToggle)

            VStack(alignment: .leading, spacing: copyGap) {
                Text(row.title)
                    .typeStyle(.taskTitle)
                    .foregroundStyle(titleColour)
                    .strikethrough(row.state == .done, color: Color.system.text.muted)

                if let meta {
                    Text(meta)
                        .typeStyle(.taskMeta)
                        .foregroundStyle(metaColour)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Hidden on a done row: a duration is an estimate you set beforehand, and once the
            // row is struck through it is spent time.
            if row.state != .done, let duration = row.duration {
                Text(duration.formatted)
                    .typeStyle(.duration)
                    .foregroundStyle(durationColour)
                    .layoutPriority(1)
            }
        }
        .padding(.horizontal, sideInset)
        .padding(.vertical, topInset)
        .contentShape(Rectangle())
        .onTapGesture(perform: onOpen)
        .accessibilityElement(children: .combine)
    }

    /// Tag name, plus the word `missed`. Coral ring and coral duration are a colour-only
    /// signal; this is the channel that survives without colour vision.
    private var meta: String? {
        var parts: [String] = []
        if let tagName = row.tagName { parts.append(tagName) }
        if row.state == .missed { parts.append("missed") }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    private var titleColour: Color {
        row.state == .done ? Color.system.text.muted : Color.system.text.primary
    }

    private var metaColour: Color {
        row.state == .done ? Color.system.text.faint : Color.system.text.muted
    }

    private var durationColour: Color {
        row.state == .missed ? Color.system.destructive : Color.system.text.muted
    }
}
