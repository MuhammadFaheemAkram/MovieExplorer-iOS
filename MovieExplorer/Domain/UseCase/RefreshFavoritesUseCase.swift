//
//  RefreshFavoritesUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

/// Downloads the favorites from the server (they no longer live on the phone).
struct RefreshFavoritesUseCase: Sendable {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func callAsFunction() async throws {
        try await repository.refreshFavorites()
    }
}
