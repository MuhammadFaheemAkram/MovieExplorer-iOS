//
//  SettingsViewModel.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
import Observation

/// Drives the Settings screen. Observes persisted settings for the initial values,
/// and applies each change optimistically (for an instant UI response) while
/// persisting it through the store.
@MainActor
@Observable
final class SettingsViewModel {
    private(set) var settings = AppSettings()

    private let observeSettings: ObserveSettingsUseCase
    private let updateTheme: UpdateThemeUseCase
    private let updateLanguage: UpdateLanguageUseCase

    init(
        observeSettings: ObserveSettingsUseCase,
        updateTheme: UpdateThemeUseCase,
        updateLanguage: UpdateLanguageUseCase
    ) {
        self.observeSettings = observeSettings
        self.updateTheme = updateTheme
        self.updateLanguage = updateLanguage
    }

    /// Long-running: reflects the persisted settings (re-subscribes on each appear).
    func observe() async {
        for await settings in observeSettings() {
            self.settings = settings
        }
    }

    func selectTheme(_ theme: AppTheme) {
        settings.theme = theme              // optimistic; the store confirms it
        Task { await updateTheme(theme) }
    }

    func selectLanguage(_ language: ContentLanguage) {
        settings.language = language
        Task { await updateLanguage(language) }
    }
}
