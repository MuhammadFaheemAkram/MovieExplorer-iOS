//
//  UpdateThemeUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Persists the chosen appearance.
struct UpdateThemeUseCase: Sendable {
    private let repository: SettingsRepository

    init(repository: SettingsRepository) {
        self.repository = repository
    }

    func callAsFunction(_ theme: AppTheme) async {
        await repository.updateTheme(theme)
    }
}
