//
//  AppTheme.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// User-selectable appearance. `system` follows the device setting; `light`/`dark`
/// force a `preferredColorScheme`. A plain, UIKit/SwiftUI-free domain enum so it
/// can live in the domain layer; the SwiftUI mapping is a separate UI extension.
enum AppTheme: String, CaseIterable, Sendable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
}
