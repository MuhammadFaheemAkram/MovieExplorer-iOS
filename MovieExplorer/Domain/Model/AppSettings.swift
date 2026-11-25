//
//  AppSettings.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// The app's persisted preferences as one value type. Observed as a stream so the
/// UI (and the root's `preferredColorScheme`) updates immediately when it changes.
struct AppSettings: Sendable, Equatable {
    var theme: AppTheme = .system
    var language: ContentLanguage = .en
    /// API integration: shows the Add / Edit / Delete buttons. Off by default.
    /// It only HIDES the buttons: the API has no login yet, so it is a UI
    /// switch, not security (the same as the Android app).
    var movieManagementEnabled: Bool = false
}
