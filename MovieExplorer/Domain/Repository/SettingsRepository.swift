//
//  SettingsRepository.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Repository contract for app settings.
///
/// Hides the `@AppStorage`/`UserDefaults`-backed store behind a protocol so views
/// never read `UserDefaults` directly and settings can be faked in tests. Settings
/// are *observed* so a change updates every screen (and the app's color scheme).
protocol SettingsRepository: Sendable {
    func observeSettings() -> AsyncStream<AppSettings>
    func updateTheme(_ theme: AppTheme) async
    func updateLanguage(_ language: ContentLanguage) async
    func updateMovieManagement(_ enabled: Bool) async
}
