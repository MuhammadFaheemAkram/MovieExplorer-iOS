//
//  SearchMoviesUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Searches movies by title.
///
/// Owns the "empty query" rule in one place so every caller behaves the same: a
/// blank or whitespace-only query yields no results without touching the data
/// source.
struct SearchMoviesUseCase: Sendable {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func callAsFunction(query: String) async throws -> [Movie] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        return try await repository.searchMovies(trimmed)
    }
}
