//
//  Theme.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import CoreGraphics

/// Central layout constants for the design system.
///
/// Centralizing spacing, corner radius and icon sizing keeps every screen
/// visually consistent and turns a global tweak into a one-line change instead
/// of a project-wide find-and-replace. Namespaced with caseless enums so the
/// values are grouped but can never be instantiated.
enum Theme {
    enum Spacing {
        static let xxSmall: CGFloat = 4
        static let xSmall: CGFloat = 8
        static let small: CGFloat = 12
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let xLarge: CGFloat = 32
    }

    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 20
    }

    enum IconSize {
        static let small: CGFloat = 20
        static let medium: CGFloat = 28
        static let large: CGFloat = 44
    }
}
