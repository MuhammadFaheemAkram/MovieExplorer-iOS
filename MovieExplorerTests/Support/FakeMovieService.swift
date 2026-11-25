//
//  FakeMovieService.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation
@testable import MovieExplorer

/// An in-memory `MovieService`: a tiny fake server, so the REAL
/// `MovieRepositoryImpl` can be tested without the network.
/// Behaves like the API: favorites newest first, delete removes the favorite.
actor FakeMovieService: MovieService {
    private(set) var movies: [MovieDTO]
    private(set) var favoriteIDs: [Int] = []
    private(set) var requestLog: [String] = []
    private var nextID = 100

    init(movies: [MovieDTO] = [.fixture(id: 1), .fixture(id: 2, title: "Second")]) {
        self.movies = movies
    }

    func movies(search: String?, limit: Int, offset: Int) async throws -> MovieListDTO {
        requestLog.append("GET movies")
        let items = movies.map { withFavorite($0) }
        return MovieListDTO(items: items, total: items.count, limit: limit, offset: offset)
    }

    func movieDetails(id: Int) async throws -> MovieDTO {
        guard let movie = movies.first(where: { $0.id == id }) else {
            throw AppError.server(message: "Movie with id \(id) was not found.", statusCode: 404)
        }
        return withFavorite(movie)
    }

    func createMovie(_ request: MovieRequestDTO) async throws -> MovieDTO {
        requestLog.append("POST movies")
        nextID += 1
        let created = MovieDTO.fixture(id: nextID, title: request.title)
        movies.append(created)
        return created
    }

    func updateMovie(id: Int, _ request: MovieRequestDTO) async throws -> MovieDTO {
        requestLog.append("PATCH movies/\(id)")
        let updated = MovieDTO.fixture(id: id, title: request.title)
        movies = movies.map { $0.id == id ? updated : $0 }
        return withFavorite(updated)
    }

    func deleteMovie(id: Int) async throws {
        requestLog.append("DELETE movies/\(id)")
        movies.removeAll { $0.id == id }
        favoriteIDs.removeAll { $0 == id } // ON DELETE CASCADE
    }

    func favorites(limit: Int, offset: Int) async throws -> MovieListDTO {
        requestLog.append("GET favorites")
        let items = favoriteIDs.compactMap { id in movies.first { $0.id == id }.map(withFavorite) }
        return MovieListDTO(items: items, total: items.count, limit: limit, offset: offset)
    }

    func addFavorite(movieID: Int) async throws -> MovieDTO {
        requestLog.append("PUT favorites/\(movieID)")
        favoriteIDs.removeAll { $0 == movieID }
        favoriteIDs.insert(movieID, at: 0)
        return try await movieDetails(id: movieID)
    }

    func removeFavorite(movieID: Int) async throws {
        requestLog.append("DELETE favorites/\(movieID)")
        favoriteIDs.removeAll { $0 == movieID }
    }

    private func withFavorite(_ movie: MovieDTO) -> MovieDTO {
        MovieDTO(
            id: movie.id, title: movie.title, overview: movie.overview,
            posterURL: movie.posterURL, backdropURL: movie.backdropURL,
            rating: movie.rating, releaseYear: movie.releaseYear, genres: movie.genres,
            isFavorite: favoriteIDs.contains(movie.id)
        )
    }
}

extension MovieDTO {
    static func fixture(id: Int, title: String = "Test Movie") -> MovieDTO {
        MovieDTO(
            id: id, title: title, overview: "An overview.",
            posterURL: "https://picsum.photos/seed/\(id)/500/750",
            backdropURL: "https://picsum.photos/seed/\(id)-b/1200/675",
            rating: 7.5, releaseYear: 2026, genres: ["Drama"], isFavorite: false
        )
    }
}

extension MovieDraft {
    static func fixture(title: String = "New Movie") -> MovieDraft {
        MovieDraft(
            title: title, overview: "An overview.",
            posterURL: "https://picsum.photos/seed/x/500/750",
            backdropURL: "https://picsum.photos/seed/x-b/1200/675",
            rating: 7, releaseYear: 2026, genres: ["Drama"]
        )
    }
}
