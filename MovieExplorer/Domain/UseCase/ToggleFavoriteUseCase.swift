//
//  ToggleFavoriteUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Adds or removes a movie from favorites. Because favorites are observed, the UI
/// updates itself once the store publishes the change — callers don't mutate any
/// local state.
struct ToggleFavoriteUseCase: Sendable {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func callAsFunction(_ movie: Movie) async throws {
        try await repository.toggleFavorite(movie)
    }
}
