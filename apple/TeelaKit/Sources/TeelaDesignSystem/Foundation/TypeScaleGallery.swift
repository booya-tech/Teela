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
    @ScaledMetric private var pointSize: CGFloat

    init(name: String, style: TypeStyle, sample: String) {
        self.name = name
        self.style = style
        self.sample = sample
        _pointSize = ScaledMetric(wrappedValue: style.size, relativeTo: style.textStyle)
    }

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
        let spec = String(format: "%g", style.size)
        let now = String(format: "%.1f", pointSize)
        let natural = String(format: "%.1f", style.naturalLineHeight(at: pointSize))
        let target = style.lineHeight.map { String(format: "%.0f", $0 * pointSize / style.size) } ?? "—"
        let reach = style.lineHeight.map {
            $0 * pointSize / style.size < style.naturalLineHeight(at: pointSize)
                ? "unreachable"
                : "+" + String(format: "%.2f", style.lineSpacing(at: pointSize))
        } ?? "—"
        return "\(name) · \(spec)→\(now)pt · line \(target)/nat \(natural) · \(reach)"
    }
}

private var gallery: some View {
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

#Preview("Type · default") { gallery }

#Preview("Type · AX1 ceiling") {
    gallery.environment(\.dynamicTypeSize, .accessibility1)
}

#Preview("Type · AX5, capped") {
    gallery.teelaTypeScaleCap().environment(\.dynamicTypeSize, .accessibility5)
}
#endif
