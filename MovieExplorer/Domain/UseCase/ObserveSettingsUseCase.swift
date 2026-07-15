//
//  ObserveSettingsUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Streams the current `AppSettings` and every subsequent change.
struct ObserveSettingsUseCase: Sendable {
    private let repository: SettingsRepository

    init(repository: SettingsRepository) {
        self.repository = repository
    }

    func callAsFunction() -> AsyncStream<AppSettings> {
        repository.observeSettings()
    }
}
