//
//  AppTheme+ColorScheme.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// UI-layer mapping from the domain `AppTheme` to SwiftUI's `ColorScheme`.
///
/// Kept out of the domain model so `AppTheme` stays free of SwiftUI. `system`
/// maps to `nil`, which tells SwiftUI to follow the device setting.
extension AppTheme {
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
