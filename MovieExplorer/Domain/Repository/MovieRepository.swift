//
//  MovieRepository.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Repository contract for movie data.
///
/// The single seam between features and data sources. API integration: the
/// SERVER is now the source of truth for movies AND favorites (the SwiftData
/// favorites store is gone, as the Room one was in the Android app), and the
/// catalog can be changed: create, edit, delete.
protocol MovieRepository: Sendable {
    func trendingMovies() async throws -> [Movie]
    func searchMovies(_ query: String) async throws -> [Movie]
    func movieDetails(id: Int) async throws -> Movie

    /// Favorites are *observed* (a stream), so every screen updates when one
    /// is toggled. The stream emits once the list is known (after
    /// `refreshFavorites()` or a trending load), then after every change.
    func observeFavorites() -> AsyncStream<[Movie]>
    func refreshFavorites() async throws
    func isFavorite(id: Int) async -> Bool
    func toggleFavorite(_ movie: Movie) async throws

    /// API integration: add, edit and delete movies.
    func createMovie(_ draft: MovieDraft) async throws -> Movie
    func updateMovie(id: Int, _ draft: MovieDraft) async throws -> Movie
    func deleteMovie(id: Int) async throws

    /// Emits a new number after every create / edit / delete, so screens that
    /// keep their own copy of movies (Home, Search, Details) know to reload.
    func observeCatalogChanges() -> AsyncStream<Int>
}
