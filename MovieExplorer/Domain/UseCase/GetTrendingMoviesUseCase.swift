//
//  GetTrendingMoviesUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Fetches trending movies.
///
/// A thin, single-purpose wrapper over the repository. Use cases keep view models
/// free of data-access wiring and give each user intent a small, testable unit.
/// `callAsFunction` lets callers invoke it like a function: `try await getTrending()`.
struct GetTrendingMoviesUseCase: Sendable {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func callAsFunction() async throws -> [Movie] {
        try await repository.trendingMovies()
    }
}
