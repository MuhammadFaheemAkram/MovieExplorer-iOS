//
//  RemoteMovieService.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

/// `MovieService` over HTTP: the Movie Explorer FastAPI backend.
///
/// Replaces `FakeMovieService` (bundled JSON). Each function is one request;
/// errors and decoding live in `APIClient`.
struct RemoteMovieService: MovieService {
    private let client: APIClient

    init(client: APIClient = APIClient()) {
        self.client = client
    }

    func movies(search: String?, limit: Int, offset: Int) async throws -> MovieListDTO {
        var query = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "offset", value: String(offset))
        ]
        if let search, !search.isEmpty {
            query.append(URLQueryItem(name: "search", value: search))
        }
        return try await client.get("movies", query: query)
    }

    func movieDetails(id: Int) async throws -> MovieDTO {
        try await client.get("movies/\(id)")
    }

    func createMovie(_ request: MovieRequestDTO) async throws -> MovieDTO {
        try await client.send("POST", "movies", body: request)
    }

    func updateMovie(id: Int, _ request: MovieRequestDTO) async throws -> MovieDTO {
        try await client.send("PATCH", "movies/\(id)", body: request)
    }

    func deleteMovie(id: Int) async throws {
        try await client.sendWithoutResponse("DELETE", "movies/\(id)")
    }

    func favorites(limit: Int, offset: Int) async throws -> MovieListDTO {
        try await client.get("favorites", query: [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "offset", value: String(offset))
        ])
    }

    func addFavorite(movieID: Int) async throws -> MovieDTO {
        try await client.send("PUT", "favorites/\(movieID)")
    }

    func removeFavorite(movieID: Int) async throws {
        try await client.sendWithoutResponse("DELETE", "favorites/\(movieID)")
    }
}
