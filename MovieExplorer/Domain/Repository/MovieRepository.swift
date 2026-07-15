//
//  MovieRepository.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Repository contract for movie data.
///
/// The single seam between features and data sources: it hides the fake API and
/// (from Phase 3) the SwiftData favorites store behind one protocol declared in
/// the domain layer, so view models depend on domain types only. `Sendable`
/// because it's consumed from async contexts.
protocol MovieRepository: Sendable {
    func trendingMovies() async throws -> [Movie]
    func searchMovies(_ query: String) async throws -> [Movie]
    func movieDetails(id: Int) async throws -> Movie

    /// Favorites are *observed* (a stream), not fetched once, so the UI can be
    /// the single source of truth and update live. Backed by SwiftData from
    /// Phase 3; stubbed before then.
    func observeFavorites() -> AsyncStream<[Movie]>
    func isFavorite(id: Int) async -> Bool
    func toggleFavorite(_ movie: Movie) async throws
}
