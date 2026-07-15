//
//  ObserveFavoritesUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Streams the current set of favorite movies and every subsequent change.
///
/// Returning an `AsyncStream` (rather than a one-shot fetch) is what lets the
/// Favorites screen — and the favorite hearts on Home/Details — stay in sync with
/// SwiftData as the single source of truth.
struct ObserveFavoritesUseCase: Sendable {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func callAsFunction() -> AsyncStream<[Movie]> {
        repository.observeFavorites()
    }
}
