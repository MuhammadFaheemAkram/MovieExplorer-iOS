//
//  MovieRepositoryImpl.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Default `MovieRepository`: the Movie Explorer API, plus two in-memory
/// broadcasts so screens stay in sync without asking the server again.
///
///   favorites       toggled on Details -> the heart on Home updates too
///   catalogChanges  a movie added / edited / deleted -> Home, Search and
///                   Details reload their own copies
///
/// The same design as the Android app's `DefaultMovieRepository` (two
/// StateFlows). Writes go to the server FIRST; the broadcasts change only
/// when the server said yes.
final class MovieRepositoryImpl: MovieRepository {
    private let service: MovieService
    private let favorites: Broadcast<[Movie]>
    private let catalogChanges: Broadcast<Int>

    /// The app has no paging yet: one generous page (the API allows 100).
    static let trendingPageSize = 50
    static let searchPageSize = 50
    static let favoritesPageSize = 100

    init(
        service: MovieService,
        favorites: Broadcast<[Movie]> = Broadcast(),
        catalogChanges: Broadcast<Int> = Broadcast()
    ) {
        self.service = service
        self.favorites = favorites
        self.catalogChanges = catalogChanges
    }

    // MARK: - Reading

    /// The movies AND the favorites, loaded at the same time (`async let`
    /// starts both requests before awaiting either), so Home's hearts are
    /// right from the first frame.
    func trendingMovies() async throws -> [Movie] {
        async let page = service.movies(search: nil, limit: Self.trendingPageSize, offset: 0)
        async let favoritePage = service.favorites(limit: Self.favoritesPageSize, offset: 0)
        let (movies, favoriteMovies) = try await (page, favoritePage)
        await favorites.send(favoriteMovies.items.map { $0.toDomain(isFavorite: true) })
        return movies.items.map { $0.toDomain() }
    }

    func searchMovies(_ query: String) async throws -> [Movie] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        return try await service.movies(search: trimmed, limit: Self.searchPageSize, offset: 0)
            .items.map { $0.toDomain() }
    }

    func movieDetails(id: Int) async throws -> Movie {
        try await service.movieDetails(id: id).toDomain()
    }

    // MARK: - Favorites

    func observeFavorites() -> AsyncStream<[Movie]> {
        forward(favorites)
    }

    func refreshFavorites() async throws {
        let page = try await service.favorites(limit: Self.favoritesPageSize, offset: 0)
        await favorites.send(page.items.map { $0.toDomain(isFavorite: true) })
    }

    func isFavorite(id: Int) async -> Bool {
        await favorites.value?.contains { $0.id == id } ?? false
    }

    /// What the user SEES (`movie.isFavorite`) decides the action. PUT and
    /// DELETE are idempotent on the server, so a retried tap is harmless.
    func toggleFavorite(_ movie: Movie) async throws {
        if movie.isFavorite {
            try await service.removeFavorite(movieID: movie.id)
            await favorites.update { current in
                (current ?? []).filter { $0.id != movie.id }
            }
        } else {
            let added = try await service.addFavorite(movieID: movie.id).toDomain(isFavorite: true)
            // Newest first, like the server's order.
            await favorites.update { current in
                [added] + (current ?? []).filter { $0.id != movie.id }
            }
        }
    }

    // MARK: - Writing

    func createMovie(_ draft: MovieDraft) async throws -> Movie {
        let created = try await service.createMovie(draft.toRequestDTO()).toDomain()
        await catalogChanges.update { ($0 ?? 0) + 1 }
        return created
    }

    func updateMovie(id: Int, _ draft: MovieDraft) async throws -> Movie {
        let updated = try await service.updateMovie(id: id, draft.toRequestDTO()).toDomain()
        // A favorite that was edited: show the new title/rating there too.
        await favorites.update { current in
            (current ?? []).map { $0.id == id ? Self.markedFavorite(updated) : $0 }
        }
        await catalogChanges.update { ($0 ?? 0) + 1 }
        return updated
    }

    func deleteMovie(id: Int) async throws {
        try await service.deleteMovie(id: id)
        // The server also deleted its favorite row (ON DELETE CASCADE): mirror that.
        await favorites.update { current in
            (current ?? []).filter { $0.id != id }
        }
        await catalogChanges.update { ($0 ?? 0) + 1 }
    }

    func observeCatalogChanges() -> AsyncStream<Int> {
        forward(catalogChanges)
    }

    // MARK: - Helpers

    private static func markedFavorite(_ movie: Movie) -> Movie {
        var movie = movie
        movie.isFavorite = true
        return movie
    }

    /// The broadcast's `stream()` is actor-isolated (async), but callers need
    /// a stream synchronously: forward it through a stream we create here.
    private func forward<Value: Sendable>(_ broadcast: Broadcast<Value>) -> AsyncStream<Value> {
        AsyncStream { continuation in
            let task = Task {
                for await value in await broadcast.stream() {
                    continuation.yield(value)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}
