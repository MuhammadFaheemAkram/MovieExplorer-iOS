//
//  UpdateLanguageUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Persists the chosen content language.
struct UpdateLanguageUseCase: Sendable {
    private let repository: SettingsRepository

    init(repository: SettingsRepository) {
        self.repository = repository
    }

    func callAsFunction(_ language: ContentLanguage) async {
        await repository.updateLanguage(language)
    }
}
