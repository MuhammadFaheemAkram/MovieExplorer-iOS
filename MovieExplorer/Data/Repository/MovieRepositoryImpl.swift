//
//  MovieRepositoryImpl.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Default `MovieRepository`.
///
/// Combines two data sources behind one protocol: the network (`MovieService`,
/// mapped DTO→domain) and local favorites (`FavoritesStore`, SwiftData). Trending
/// and search return movies with `isFavorite == false`; favorite state is layered
/// in by the view models observing `observeFavorites()`, keeping the store the
/// single source of truth for what's favorited.
final class MovieRepositoryImpl: MovieRepository {
    private let service: MovieService
    private let favoritesStore: FavoritesStore

    init(service: MovieService, favoritesStore: FavoritesStore) {
        self.service = service
        self.favoritesStore = favoritesStore
    }

    // MARK: - Network

    func trendingMovies() async throws -> [Movie] {
        try await service.trendingMovies().map { $0.toDomain() }
    }

    func searchMovies(_ query: String) async throws -> [Movie] {
        try await service.searchMovies(query: query).map { $0.toDomain() }
    }

    func movieDetails(id: Int) async throws -> Movie {
        try await service.movieDetails(id: id).toDomain()
    }

    // MARK: - Favorites (SwiftData)

    func observeFavorites() -> AsyncStream<[Movie]> {
        // Forward the store actor's stream through a stream we can return
        // synchronously (the store call is async because it's actor-isolated).
        AsyncStream { continuation in
            let task = Task {
                for await favorites in await favoritesStore.observe() {
                    continuation.yield(favorites)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    func isFavorite(id: Int) async -> Bool {
        await favoritesStore.isFavorite(id: id)
    }

    func toggleFavorite(_ movie: Movie) async throws {
        try await favoritesStore.toggle(movie)
    }
}
