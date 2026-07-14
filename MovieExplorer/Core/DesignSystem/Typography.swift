//
//  Typography.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Semantic font tokens.
///
/// Built on top of the system text styles (`.largeTitle`, `.headline`, …) so the
/// UI scales automatically with Dynamic Type while still exposing a small,
/// consistent type ramp. Names are deliberately distinct from SwiftUI's built-in
/// `Font` statics (e.g. `.body`, `.caption`) to avoid shadowing them.
extension Font {
    static let screenTitle = Font.largeTitle.weight(.bold)
    static let sectionTitle = Font.title2.weight(.semibold)
    static let cardTitle = Font.headline
    static let cardSubtitle = Font.subheadline
    static let metadata = Font.footnote
    static let badge = Font.caption.weight(.semibold)
}
