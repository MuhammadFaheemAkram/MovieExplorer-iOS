//
//  Color+Tokens.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Semantic color tokens.
///
/// Views reference *intent* (`.primaryText`, `.favorite`) rather than raw
/// colors, so light/dark support and any future re-theming live in one place.
/// Built purely on SwiftUI's own color tokens to keep the app UIKit-free, per
/// the project's "SwiftUI only" convention. Surface/background colors are
/// intentionally left to system defaults and native `ShapeStyle`s (materials).
extension Color {
    static let primaryText = Color.primary
    static let secondaryText = Color.secondary
    static let accent = Color.accentColor
    static let ratingStar = Color.yellow
    static let favorite = Color.red
    static let warning = Color.orange
}
