//
//  TypeStyle.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/22/26.
//

import CoreText
import SwiftUI

/// A role from the Meridian spec. Font, tracking and line height travel together —
/// SwiftUI splits them across `Font` and two `View` modifiers, and a call site that
/// applies the font but forgets the tracking silently breaks the ledger column.
public struct TypeStyle: Sendable {
    let family: FontFamily
    let size: CGFloat
    let weight: CGFloat
    let width: CGFloat
    let opticalSize: CGFloat?
    let lineHeight: CGFloat?
    let tracking: CGFloat
    let textCase: Text.Case?

    init(_ family: FontFamily, size: CGFloat, weight: CGFloat, width: CGFloat = 100,
         opticalSize: CGFloat? = nil, lineHeight: CGFloat? = nil,
         tracking: CGFloat = 0, textCase: Text.Case? = nil) {
        self.family = family
        self.size = size
        self.weight = weight
        self.width = width
        self.opticalSize = opticalSize
        self.lineHeight = lineHeight
        self.tracking = tracking
        self.textCase = textCase
    }
}

public extension TypeStyle {
    static let date      = TypeStyle(.display, size: 34,   weight: 800, opticalSize: 14, lineHeight: 36, tracking: -0.85)
    static let headline  = TypeStyle(.display, size: 28,   weight: 800, opticalSize: 14, lineHeight: 33)
    static let taskTitle = TypeStyle(.text,    size: 15,   weight: 500, lineHeight: 19, tracking: -0.15)
    static let taskMeta  = TypeStyle(.text,    size: 11.5, weight: 400, lineHeight: 14)
    static let body      = TypeStyle(.text,    size: 15,   weight: 400, lineHeight: 17)
    static let duration  = TypeStyle(.mono,    size: 10,   weight: 500, tracking: -0.20)
    static let eyebrow   = TypeStyle(.mono,    size: 10,   weight: 500, tracking: 1.40, textCase: .uppercase)
    static let capacity  = TypeStyle(.mono,    size: 10,   weight: 400, tracking: 0.10)

    static let groupPill = eyebrow
    static let nowLabel  = eyebrow
}

extension TypeStyle {
    var ctFont: CTFont {
        var axes: [UInt32: CGFloat] = [FontAxis.weight: weight, FontAxis.width: width]
        if let opticalSize { axes[FontAxis.opticalSize] = opticalSize }
        return teelaCTFont(family, size: size, axes: axes)
    }

    var font: Font { Font(ctFont) }

    var naturalLineHeight: CGFloat {
        let f = ctFont
        return CTFontGetAscent(f) + CTFontGetDescent(f) + CTFontGetLeading(f)
    }

    /// `lineSpacing` adds to the font's own line box, so any target below the natural
    /// height is unreachable. Four of the five targets in the spec are — see the gallery,
    /// which shows the shortfall per role.
    var lineSpacing: CGFloat {
        guard let lineHeight else { return 0 }
        return max(0, lineHeight - naturalLineHeight)
    }
}

public extension View {
    func typeStyle(_ style: TypeStyle) -> some View {
        font(style.font)
            .tracking(style.tracking)
            .lineSpacing(style.lineSpacing)
            .textCase(style.textCase)
    }
}
