//
//  UpdateMovieManagementUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

/// Turns the Add / Edit / Delete buttons on or off (Settings > Manage movies).
struct UpdateMovieManagementUseCase: Sendable {
    private let repository: SettingsRepository

    init(repository: SettingsRepository) {
        self.repository = repository
    }

    func callAsFunction(_ enabled: Bool) async {
        await repository.updateMovieManagement(enabled)
    }
}
