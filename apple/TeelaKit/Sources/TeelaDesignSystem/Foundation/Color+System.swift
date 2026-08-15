//
//  Color+System.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/10/26.
//

import SwiftUI

public extension Color {
    /// Teela's design-system colours. Views name tokens from here, never a hex value,
    /// so re-theming is a change to `Colors.xcassets` rather than to views.
    /// Names mirror the Figma collection "Todo App · Tokens" one-for-one; each asset
    /// carries the Light Mint value in its Any slot and Dark Mint in its Dark slot.
    static let system = SystemColors()
}

public struct SystemColors: Sendable {
    public let bg = BackgroundColors()
    public let text = TextColors()
    public let border = BorderColors()
    public let priority = PriorityColors()

    public var accent: Color { asset("mint500") }

    /// Steps away from the background rather than in a fixed direction: lighter than
    /// `accent` in dark, darker in light. Moving the other way reads as disabled.
    public var accentPressed: Color { asset("mint300") }

    public var accentSubtle: Color { asset("mintTint") }

    /// Near-black in both modes. `accent` is a pale mint on light and dark alike, so an
    /// inverting "on accent" would fail contrast in light — white on `mint500` #89D7B7
    /// is ~1.9:1. The asset name's "900" tracks its role on `accent`, not its lightness.
    public var onAccent: Color { asset("mint900") }

    public var destructive: Color { asset("accentCoral") }

    public struct BackgroundColors: Sendable {
        public var base: Color { asset("bgBase") }
        public var raised: Color { asset("bgRaised") }
        public var field: Color { asset("bgField") }
        public var sheet: Color { asset("bgSheet") }

        /// Mint-cast surface for chips and group pills — reads as "accent-adjacent"
        /// without the weight of `accentSubtle`. Mirrors Figma's `surface/tint`.
        public var tint: Color { asset("surfaceTint") }
    }

    public struct TextColors: Sendable {
        public var primary: Color { asset("textPrimary") }
        public var secondary: Color { asset("textSecondary") }

        /// ~3.8:1 light, ~4.0:1 dark on `bg.base` — under the 4.5:1 AA floor in both.
        /// Icons and large text only.
        public var muted: Color { asset("textMuted") }

        /// ~2.1:1 light, ~2.2:1 dark on `bg.base`. Decorative and disabled states only.
        public var faint: Color { asset("textFaint") }
    }

    public struct BorderColors: Sendable {
        public var hairline: Color { asset("borderHairline") }
    }

    public struct PriorityColors: Sendable {
        public var low: Color { asset("textMuted") }
        public var normal: Color { asset("textSecondary") }
        public var high: Color { asset("accentCoral") }

        /// Shares coral with `high` until the designer supplies a distinct hue.
        public var urgent: Color { asset("accentCoral") }
    }
}

private func asset(_ name: String) -> Color {
    Color(name, bundle: .module)
}
