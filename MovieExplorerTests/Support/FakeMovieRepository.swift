//
//  FakeMovieRepository.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
@testable import MovieExplorer

/// Protocol-based fake for `MovieRepository`.
///
/// Configurable results + call spies let tests drive use cases and view models
/// without any real network or persistence. `@unchecked Sendable` is acceptable
/// here because tests exercise it serially (await each call before the next).
final class FakeMovieRepository: MovieRepository, @unchecked Sendable {
    var trendingResult: Result<[Movie], Error> = .success([])
    var searchCatalog: [Movie] = []
    var searchError: Error?
    var detailsResult: Result<Movie, Error>?

    private(set) var trendingCallCount = 0
    private(set) var searchCallCount = 0
    private(set) var lastSearchQuery: String?
    private(set) var toggleCallCount = 0
    private(set) var lastToggledMovie: Movie?

    func trendingMovies() async throws -> [Movie] {
        trendingCallCount += 1
        return try trendingResult.get()
    }

    func searchMovies(_ query: String) async throws -> [Movie] {
        searchCallCount += 1
        lastSearchQuery = query
        if let searchError { throw searchError }
        return searchCatalog.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    func movieDetails(id: Int) async throws -> Movie {
        if let detailsResult { return try detailsResult.get() }
        guard let match = searchCatalog.first(where: { $0.id == id }) else { throw AppError.notFound }
        return match
    }

    // Favorites: the real repository is covered by MovieRepositoryImplTests;
    // here we just spy on the calls so view-model wiring can be verified.
    func observeFavorites() -> AsyncStream<[Movie]> { AsyncStream { $0.finish() } }
    func refreshFavorites() async throws {
        refreshFavoritesCallCount += 1
        if let refreshFavoritesError { throw refreshFavoritesError }
    }
    func isFavorite(id: Int) async -> Bool { false }
    func toggleFavorite(_ movie: Movie) async throws {
        toggleCallCount += 1
        lastToggledMovie = movie
    }

    // MARK: - API integration: writes

    var writeError: Error?
    var refreshFavoritesError: Error?
    private(set) var refreshFavoritesCallCount = 0
    private(set) var createdDrafts: [MovieDraft] = []
    private(set) var updatedDrafts: [(id: Int, draft: MovieDraft)] = []
    private(set) var deletedIDs: [Int] = []

    func createMovie(_ draft: MovieDraft) async throws -> Movie {
        if let writeError { throw writeError }
        createdDrafts.append(draft)
        return .fixture(id: 100, title: draft.title)
    }

    func updateMovie(id: Int, _ draft: MovieDraft) async throws -> Movie {
        if let writeError { throw writeError }
        updatedDrafts.append((id, draft))
        return .fixture(id: id, title: draft.title)
    }

    func deleteMovie(id: Int) async throws {
        if let writeError { throw writeError }
        deletedIDs.append(id)
    }

    func observeCatalogChanges() -> AsyncStream<Int> { AsyncStream { $0.finish() } }
}
