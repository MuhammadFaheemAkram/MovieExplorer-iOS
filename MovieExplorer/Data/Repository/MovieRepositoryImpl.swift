//
//  MovieRepositoryImpl.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Default `MovieRepository`.
///
/// Phase 2 implements the network portion by mapping DTOs from `MovieService`
/// into domain models. The favorites methods are intentionally stubbed until
/// Phase 3 wires SwiftData; keeping them here behind the protocol means callers
/// never change when persistence arrives.
final class MovieRepositoryImpl: MovieRepository {
    private let service: MovieService

    init(service: MovieService) {
        self.service = service
    }

    func trendingMovies() async throws -> [Movie] {
        try await service.trendingMovies().map { $0.toDomain() }
    }

    func searchMovies(_ query: String) async throws -> [Movie] {
        try await service.searchMovies(query: query).map { $0.toDomain() }
    }

    func movieDetails(id: Int) async throws -> Movie {
        try await service.movieDetails(id: id).toDomain()
    }

    // MARK: - Favorites (stubbed until Phase 3)

    func observeFavorites() -> AsyncStream<[Movie]> {
        AsyncStream { $0.finish() }
    }

    func isFavorite(id: Int) async -> Bool { false }

    func toggleFavorite(_ movie: Movie) async throws {
        // No-op until Phase 3 persists favorites with SwiftData.
    }
}
