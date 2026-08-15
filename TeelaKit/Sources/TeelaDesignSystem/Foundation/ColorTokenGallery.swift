//
//  ColorTokenGallery.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/10/26.
//

#if DEBUG
import SwiftUI

/// Renders every colour token — a typo'd asset name fails silently at runtime.
struct ColorTokenGallery: View {
    @Environment(\.colorScheme) private var colorScheme

    private struct Token: Identifiable {
        let id = UUID()
        let name: String
        let light: String
        let dark: String
        let color: Color

        func hex(_ scheme: ColorScheme) -> String {
            scheme == .dark ? dark : light
        }
    }

    private struct TokenGroup: Identifiable {
        let id = UUID()
        let title: String
        let tokens: [Token]
    }

    private let groups: [TokenGroup] = [
        TokenGroup(title: "Background", tokens: [
            Token(name: "bg.base",   light: "F4F4F2", dark: "222222", color: Color.system.bg.base),
            Token(name: "bg.raised", light: "FFFFFF", dark: "2C2C2C", color: Color.system.bg.raised),
            Token(name: "bg.field",  light: "E9E9E5", dark: "1A1A1A", color: Color.system.bg.field),
            Token(name: "bg.sheet",  light: "FCFCFB", dark: "2A2A2A", color: Color.system.bg.sheet),
            Token(name: "bg.tint",   light: "D9EBE1", dark: "2C5046", color: Color.system.bg.tint)
        ]),
        TokenGroup(title: "Border", tokens: [
            Token(name: "border.hairline", light: "D0D0CA", dark: "424242", color: Color.system.border.hairline)
        ]),
        TokenGroup(title: "Text", tokens: [
            Token(name: "text.primary",   light: "1A1A1A", dark: "FFFFFF", color: Color.system.text.primary),
            Token(name: "text.secondary", light: "5C5C5C", dark: "A8A8A8", color: Color.system.text.secondary),
            Token(name: "text.muted",     light: "7C7C7C", dark: "808080", color: Color.system.text.muted),
            Token(name: "text.faint",     light: "ABABAB", dark: "585858", color: Color.system.text.faint)
        ]),
        TokenGroup(title: "Brand", tokens: [
            Token(name: "accent",        light: "0D7A6E", dark: "98E8DE", color: Color.system.accent),
            Token(name: "accentPressed", light: "0A6157", dark: "C4F2EC", color: Color.system.accentPressed),
            Token(name: "accentSubtle",  light: "D8F0EB", dark: "2E4A47", color: Color.system.accentSubtle),
            Token(name: "onAccent",      light: "FFFFFF", dark: "14201E", color: Color.system.onAccent),
            Token(name: "destructive",   light: "B83227", dark: "FF9D9D", color: Color.system.destructive)
        ]),
        TokenGroup(title: "Priority", tokens: [
            Token(name: "priority.low",    light: "7C7C7C", dark: "808080", color: Color.system.priority.low),
            Token(name: "priority.normal", light: "5C5C5C", dark: "A8A8A8", color: Color.system.priority.normal),
            Token(name: "priority.high",   light: "B83227", dark: "FF9D9D", color: Color.system.priority.high),
            Token(name: "priority.urgent", light: "B83227", dark: "FF9D9D", color: Color.system.priority.urgent)
        ])
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                ForEach(groups) { group in
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text(group.title)
                            .font(.headline)
                            .foregroundStyle(Color.system.text.primary)

                        ForEach(group.tokens) { token in
                            HStack(spacing: Spacing.md) {
                                RoundedRectangle(cornerRadius: Radius.sm)
                                    .fill(token.color)
                                    .frame(width: 56, height: 40)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Radius.sm)
                                            .strokeBorder(Color.system.border.hairline)
                                    )

                                VStack(alignment: .leading, spacing: Spacing.xxs) {
                                    Text(token.name)
                                        .foregroundStyle(Color.system.text.primary)
                                    Text("#\(token.hex(colorScheme))")
                                        .foregroundStyle(Color.system.text.secondary)
                                }
                                .font(.system(.footnote, design: .monospaced))

                                Spacer()
                            }
                        }
                    }
                }
            }
            .padding(Spacing.lg)
        }
        .background(Color.system.bg.base)
    }
}

#Preview("Color tokens · Dark") {
    ColorTokenGallery()
        .preferredColorScheme(.dark)
}

#Preview("Color tokens · Light") {
    ColorTokenGallery()
        .preferredColorScheme(.light)
}
#endif
