//
//  Fonts.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/22/26.
//

import CoreText
import SwiftUI

/// Addressed by typographic family name (name ID 16). The files' legacy family names
/// embed their default instance — "Martian Mono SemiExpanded", "Bricolage Grotesque
/// 96pt ExtraBold" — and neither default is what any Meridian role wants, so callers
/// always set every axis explicitly.
enum FontFamily: String {
    case display = "Bricolage Grotesque"
    case text = "Instrument Sans"
    case mono = "Martian Mono"
}

enum FontAxis {
    static let opticalSize: UInt32 = 0x6F70737A   // 'opsz'
    static let weight: UInt32 = 0x77676874        // 'wght'
    static let width: UInt32 = 0x77647468         // 'wdth'
}

/// `.process` flattens the resource tree, so the files sit at the bundle root even though
/// they live in `Resources/Fonts/` on disk. Passing a subdirectory here finds nothing and
/// every face silently falls back to SF.
private let fontsRegistered: Bool = {
    let urls = Bundle.module.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
    return !urls.isEmpty && urls.allSatisfy {
        CTFontManagerRegisterFontsForURL($0 as CFURL, .process, nil)
    }
}()

func teelaCTFont(_ family: FontFamily, size: CGFloat, axes: [UInt32: CGFloat]) -> CTFont {
    _ = fontsRegistered
    let variation = axes.reduce(into: [CFNumber: CFNumber]()) {
        $0[$1.key as CFNumber] = $1.value as CFNumber
    }
    let descriptor = CTFontDescriptorCreateWithAttributes([
        kCTFontFamilyNameAttribute: family.rawValue as CFString,
        kCTFontVariationAttribute: variation as CFDictionary
    ] as CFDictionary)
    return CTFontCreateWithFontDescriptor(descriptor, size, nil)
}

func teelaFont(_ family: FontFamily, size: CGFloat, axes: [UInt32: CGFloat]) -> Font {
    Font(teelaCTFont(family, size: size, axes: axes))
}
