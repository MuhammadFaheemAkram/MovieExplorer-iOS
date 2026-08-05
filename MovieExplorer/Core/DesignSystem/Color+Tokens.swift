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
    
    static let brand = Color(
        light: Color(red: 0.30, green: 0.36, blue: 0.90),
        dark: Color(red: 0.51, green: 0.56, blue: 0.98)
    )
    
    static let primaryText = Color.primary
    static let secondaryText = Color.secondary
    static let accent = Color.accentColor
    static let ratingStar = Color.yellow
    static let favorite = Color.red
    static let warning = Color.orange
    
    /// Builds a color that resolves to different values in light and dark mode.
    /// `nonisolated` so the `CHColor` tokens can be initialized from any context.
    nonisolated init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}
