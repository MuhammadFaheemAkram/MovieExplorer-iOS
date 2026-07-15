//
//  FakeMovieService.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Fake `MovieService` backed by bundled JSON.
///
/// It behaves like a real network client: awaits a simulated latency, can be
/// toggled to fail, and decodes `Codable` DTOs. All three endpoints are served
/// from one bundled catalog (`trending_movies.json`) — in a real app these would
/// be distinct requests, but callers can't tell the difference, which is the
/// whole point of hiding it behind `MovieService`.
final class FakeMovieService: MovieService {
    /// Flip to `true` to exercise the app's error states end-to-end.
    private let shouldThrowError = false
    private let catalogResource = "trending_movies"

    func trendingMovies() async throws -> [MovieDTO] {
        try await Task.sleep(for: .milliseconds(800))
        if shouldThrowError { throw AppError.network }
        return try Self.decodeCatalog(catalogResource)
    }

    func searchMovies(query: String) async throws -> [MovieDTO] {
        try await Task.sleep(for: .milliseconds(400))
        if shouldThrowError { throw AppError.network }
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        return try Self.decodeCatalog(catalogResource)
            .filter { $0.title.localizedCaseInsensitiveContains(trimmed) }
    }

    func movieDetails(id: Int) async throws -> MovieDTO {
        try await Task.sleep(for: .milliseconds(500))
        if shouldThrowError { throw AppError.network }
        guard let movie = try Self.decodeCatalog(catalogResource).first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        return movie
    }

    // MARK: - Bundled JSON decoding

    private static func decodeCatalog(_ resource: String) throws -> [MovieDTO] {
        guard let url = Bundle.main.url(forResource: resource, withExtension: "json") else {
            throw AppError.notFound
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([MovieDTO].self, from: data)
        } catch {
            throw AppError.decoding
        }
    }
}
