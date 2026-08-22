//
//  TypeScaleGallery.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/22/26.
//

#if DEBUG
import SwiftUI

private struct Role: View {
    let name: String
    let style: TypeStyle
    let sample: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(sample).typeStyle(style)
                .foregroundStyle(Color.system.text.primary)
            Text(detail)
                .font(.caption2)
                .foregroundStyle(Color.system.text.muted)
        }
    }

    private var detail: String {
        let natural = String(format: "%.1f", style.naturalLineHeight)
        let target = style.lineHeight.map { String(format: "%.0f", $0) } ?? "—"
        let reach = style.lineHeight.map {
            $0 < style.naturalLineHeight ? "unreachable" : "+\(String(format: "%.2f", style.lineSpacing))"
        } ?? "—"
        return "\(name) · \(Int(style.size))pt · line \(target)/nat \(natural) · \(reach)"
    }
}

#Preview("Type · Meridian roles") {
    ScrollView {
        VStack(alignment: .leading, spacing: Spacing.xl) {
            Role(name: "date", style: .date, sample: "3 August")
            Role(name: "headline", style: .headline, sample: "See what's left of your day.")
            Role(name: "taskTitle", style: .taskTitle, sample: "Draft the release notes")
            Role(name: "taskMeta", style: .taskMeta, sample: "Deep work · 4:00 PM")
            Role(name: "body", style: .body, sample: "Sign in to keep every day in sync.")
            Role(name: "duration", style: .duration, sample: "1h 25m")
            Role(name: "eyebrow", style: .eyebrow, sample: "subtasks · 1/3")
            Role(name: "capacity", style: .capacity, sample: "45m / leaves 6h 35m today")
        }
        .padding(Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Color.system.bg.base)
}
#endif
