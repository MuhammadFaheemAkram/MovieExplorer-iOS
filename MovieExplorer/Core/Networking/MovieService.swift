//
//  MovieService.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Abstraction over the movie "network" layer.
///
/// Declared as a protocol so the app depends on a contract, not a transport.
/// `FakeMovieService` (bundled JSON) implements it today; a real `URLSession`
/// client can replace it later with zero changes to callers. `Sendable` because
/// implementations are called from non-isolated async contexts (off the main
/// actor).
protocol MovieService: Sendable {
    func trendingMovies() async throws -> [MovieDTO]
    func searchMovies(query: String) async throws -> [MovieDTO]
    func movieDetails(id: Int) async throws -> MovieDTO
}
