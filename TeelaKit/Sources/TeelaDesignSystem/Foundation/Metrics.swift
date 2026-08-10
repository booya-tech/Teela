//
//  Metrics.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/9/26.
//

import Foundation

/// Teela's 4-point spacing scale. Views name a step; they never write a number.
public enum Spacing {
    public static let xxs: CGFloat = 2
    public static let xs: CGFloat = 4
    public static let sm: CGFloat = 8
    public static let md: CGFloat = 12
    public static let lg: CGFloat = 16
    public static let xl: CGFloat = 24
    public static let xxl: CGFloat = 32
    public static let xxxl: CGFloat = 48
}

/// Corner radii. There's no `pill` here on purpose — use `.capsule` for that,
/// so the shape stays correct at any height.
public enum Radius {
    public static let sm: CGFloat = 8
    public static let md: CGFloat = 12
    public static let lg: CGFloat = 16
    public static let xl: CGFloat = 22
}

public enum Layout {
    /// Smallest comfortable hit target, per the HIG.
    public static let minTapTarget: CGFloat = 44
    /// Ceiling on text column width, so iPad doesn't stretch a line to 900pt.
    public static let maxReadableWidth: CGFloat = 680
}
