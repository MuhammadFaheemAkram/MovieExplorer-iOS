//
//  FakeSettingsRepository.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation
@testable import MovieExplorer

/// Emits one fixed settings value (management on/off as the test needs).
final class FakeSettingsRepository: SettingsRepository, @unchecked Sendable {
    var settings = AppSettings()

    func observeSettings() -> AsyncStream<AppSettings> {
        let current = settings
        return AsyncStream { continuation in
            continuation.yield(current)
            continuation.finish()
        }
    }

    func updateTheme(_ theme: AppTheme) async { settings.theme = theme }
    func updateLanguage(_ language: ContentLanguage) async { settings.language = language }
    func updateMovieManagement(_ enabled: Bool) async { settings.movieManagementEnabled = enabled }
}
