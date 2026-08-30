//
//  TaskRowGallery.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/29/26.
//

#if DEBUG
import SwiftUI
import TeelaCore
import TeelaDesignSystem

/// The spec claims this row's natural type-stack height is 57.3 against a drawn 58. That has
/// been arithmetic until now — this gallery is where it gets measured.
///
/// Public so the app can run it on a device: Xcode previews cannot show real Dynamic Type
/// behaviour under the OS setting, and that is half of what this measures.
public struct TaskRowGallery: View {
    public init() {}

    private static let board = todayBoard(
        tasks: TaskItem.samples,
        tags: Tag.samples,
        now: ClockTime(hour: 14, minute: 40)!,
        today: .sampleDay,
        window: .standard
    )

    private static var rows: [TodayBoard.Row] {
        guard case let .daily(spent, ahead, _) = board.groups[0].body else { return [] }
        return spent + ahead
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                ForEach(Self.rows) { row in
                    MeasuredRow(row: row)
                }
            }
            .padding(.vertical, Spacing.xl)
            .frame(width: 350)
            .frame(maxWidth: .infinity)
        }
        .background(Color.system.bg.base)
    }
}

/// Prints the rendered height beside each row. 58 is the target; anything past about 59 means
/// the padding or the type stack is wrong.
private struct MeasuredRow: View {
    let row: TodayBoard.Row
    @State private var height: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack {
                Text(String(describing: row.state).uppercased())
                Spacer()
                Text(String(format: "%.1f pt", height))
            }
            .typeStyle(.eyebrow)
            .foregroundStyle(height > 0 && abs(height - 58) < 1
                             ? Color.system.accentPressed
                             : Color.system.text.faint)

            TaskRow(row: row, onToggle: {}, onOpen: {})
                .background(Color.system.bg.raised)
                .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        }
    }
}

#Preview("Rows · default") {
    TaskRowGallery()
}

#Preview("Rows · AX1 ceiling") {
    TaskRowGallery()
        .environment(\.dynamicTypeSize, .accessibility1)
}

#Preview("Rows · dark") {
    TaskRowGallery()
        .preferredColorScheme(.dark)
}
#endif
