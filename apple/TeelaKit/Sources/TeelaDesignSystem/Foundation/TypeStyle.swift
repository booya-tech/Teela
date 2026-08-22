//
//  TypeStyle.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/22/26.
//

import CoreText
import SwiftUI

public struct TypeStyle: Sendable {
    let family: FontFamily
    let size: CGFloat
    let weight: CGFloat
    let width: CGFloat
    let opticalSize: CGFloat?
    let lineHeight: CGFloat?
    let tracking: CGFloat
    let textCase: Text.Case?
    /// Apple scales small styles harder than large ones, so a 10pt role pinned to
    /// `.largeTitle` would barely grow while the body text around it doubled.
    let textStyle: Font.TextStyle

    init(_ family: FontFamily, size: CGFloat, weight: CGFloat, width: CGFloat = 100,
         opticalSize: CGFloat? = nil, lineHeight: CGFloat? = nil,
         tracking: CGFloat = 0, textCase: Text.Case? = nil,
         relativeTo textStyle: Font.TextStyle) {
        self.family = family
        self.size = size
        self.weight = weight
        self.width = width
        self.opticalSize = opticalSize
        self.lineHeight = lineHeight
        self.tracking = tracking
        self.textCase = textCase
        self.textStyle = textStyle
    }
}

public extension TypeStyle {
    static let date      = TypeStyle(.display, size: 34,   weight: 800, opticalSize: 14, lineHeight: 36, tracking: -0.85, relativeTo: .largeTitle)
    static let headline  = TypeStyle(.display, size: 28,   weight: 800, opticalSize: 14, lineHeight: 33, relativeTo: .title)
    static let taskTitle = TypeStyle(.text,    size: 15,   weight: 500, lineHeight: 19, tracking: -0.15, relativeTo: .body)
    static let taskMeta  = TypeStyle(.text,    size: 11.5, weight: 400, lineHeight: 14, relativeTo: .caption)
    static let body      = TypeStyle(.text,    size: 15,   weight: 400, lineHeight: 17, relativeTo: .body)
    static let duration  = TypeStyle(.mono,    size: 10,   weight: 500, tracking: -0.20, relativeTo: .caption2)
    static let eyebrow   = TypeStyle(.mono,    size: 10,   weight: 500, tracking: 1.40, textCase: .uppercase, relativeTo: .caption2)
    static let capacity  = TypeStyle(.mono,    size: 10,   weight: 400, tracking: 0.10, relativeTo: .caption2)

    static let groupPill = eyebrow
    static let nowLabel  = eyebrow
}

extension TypeStyle {
    func ctFont(at pointSize: CGFloat) -> CTFont {
        var axes: [UInt32: CGFloat] = [FontAxis.weight: weight, FontAxis.width: width]
        if let opticalSize { axes[FontAxis.opticalSize] = opticalSize }
        return teelaCTFont(family, size: pointSize, axes: axes)
    }

    func font(at pointSize: CGFloat) -> Font { Font(ctFont(at: pointSize)) }

    func naturalLineHeight(at pointSize: CGFloat) -> CGFloat {
        let f = ctFont(at: pointSize)
        return CTFontGetAscent(f) + CTFontGetDescent(f) + CTFontGetLeading(f)
    }

    func lineSpacing(at pointSize: CGFloat) -> CGFloat {
        guard let lineHeight else { return 0 }
        return max(0, lineHeight * (pointSize / size) - naturalLineHeight(at: pointSize))
    }

    /// Tracking is a point value, so it has to grow with the font — otherwise letter
    /// spacing tightens as text scales, and `eyebrow` at +1.40 is the role that shows it.
    func scaledTracking(at pointSize: CGFloat) -> CGFloat {
        tracking * (pointSize / size)
    }
}

private struct TypeStyleModifier: ViewModifier {
    let style: TypeStyle
    @ScaledMetric private var pointSize: CGFloat

    init(_ style: TypeStyle) {
        self.style = style
        _pointSize = ScaledMetric(wrappedValue: style.size, relativeTo: style.textStyle)
    }

    func body(content: Content) -> some View {
        content
            .font(style.font(at: pointSize))
            .tracking(style.scaledTracking(at: pointSize))
            .lineSpacing(style.lineSpacing(at: pointSize))
            .textCase(style.textCase)
    }
}

public extension View {
    func typeStyle(_ style: TypeStyle) -> some View {
        modifier(TypeStyleModifier(style))
    }

    /// Past one accessibility step the duration column has to reflow below the task
    /// title and the calendar cells have to restack. No Figma frame exists for either —
    /// see `meridian-spec.md` §3 "Scaling". Raise this when one does.
    func teelaTypeScaleCap() -> some View {
        dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
