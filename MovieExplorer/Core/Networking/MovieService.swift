//
//  MovieService.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// The Movie Explorer API, one function per endpoint.
///
/// Still a protocol: `RemoteMovieService` talks to the real server, and tests
/// replace it with an in-memory fake. API integration: the three read-only
/// functions of the fake API became the full set of endpoints the Android
/// app uses (create / edit / delete and server-side favorites).
protocol MovieService: Sendable {
    /// `GET /movies?search=&limit=&offset=`: best rated first; `search`
    /// matches the title OR a genre name.
    func movies(search: String?, limit: Int, offset: Int) async throws -> MovieListDTO
    /// `GET /movies/{id}`: 404 if it doesn't exist.
    func movieDetails(id: Int) async throws -> MovieDTO
    /// `POST /movies`: 201; 409 for a duplicate title + year; 422 if invalid.
    func createMovie(_ request: MovieRequestDTO) async throws -> MovieDTO
    /// `PATCH /movies/{id}`: 404 if missing; 409 if it now duplicates another.
    func updateMovie(id: Int, _ request: MovieRequestDTO) async throws -> MovieDTO
    /// `DELETE /movies/{id}`: 204; its favorite is removed too (ON DELETE CASCADE).
    func deleteMovie(id: Int) async throws
    /// `GET /favorites`: most recently added first.
    func favorites(limit: Int, offset: Int) async throws -> MovieListDTO
    /// `PUT /favorites/{id}`: idempotent, adding twice is fine.
    func addFavorite(movieID: Int) async throws -> MovieDTO
    /// `DELETE /favorites/{id}`: idempotent, 204.
    func removeFavorite(movieID: Int) async throws
}
