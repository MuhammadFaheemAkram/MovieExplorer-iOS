//
//  MovieDTO.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// One movie exactly as the Movie Explorer API sends it (`MovieResponse` in
/// the FastAPI project):
///
///     {"id": 1, "title": "Aurora Protocol", "overview": "...",
///      "posterUrl": "https://...", "backdropUrl": "https://...",
///      "rating": 8.2, "releaseYear": 2026, "genres": ["Sci-Fi"],
///      "isFavorite": false, "createdAt": "...", "updatedAt": "..."}
///
/// API integration: the JSON is now camelCase (the fake JSON was snake_case),
/// the year is a number (`releaseYear`, was a `release_date` string), and
/// `isFavorite` comes from the server. Keys the app doesn't use (`createdAt`,
/// `updatedAt`) are simply not declared: `Decodable` ignores unknown keys.
struct MovieDTO: Codable, Sendable, Equatable {
    let id: Int
    let title: String
    let overview: String
    let posterURL: String
    let backdropURL: String
    let rating: Double
    let releaseYear: Int
    let genres: [String]
    let isFavorite: Bool

    /// Swift style says `posterURL`; the JSON says `posterUrl`.
    enum CodingKeys: String, CodingKey {
        case id, title, overview, rating, releaseYear, genres, isFavorite
        case posterURL = "posterUrl"
        case backdropURL = "backdropUrl"
    }
}

/// A page of movies from `GET /movies` and `GET /favorites`:
/// `{"items": [...], "total": 16, "limit": 50, "offset": 0}`.
struct MovieListDTO: Decodable, Sendable, Equatable {
    let items: [MovieDTO]
    let total: Int
    let limit: Int
    let offset: Int
}

/// Body of `POST /movies` (create) and `PATCH /movies/{id}` (edit).
///
/// PATCH accepts partial bodies, but the form always has every field, so the
/// app simply sends them all (the same choice as the Android app).
struct MovieRequestDTO: Encodable, Sendable, Equatable {
    let title: String
    let overview: String
    let posterURL: String
    let backdropURL: String
    let rating: Double
    let releaseYear: Int
    let genres: [String]

    enum CodingKeys: String, CodingKey {
        case title, overview, rating, releaseYear, genres
        case posterURL = "posterUrl"
        case backdropURL = "backdropUrl"
    }
}

/// The API's error body: `{"detail": ...}`.
///
/// `detail` has TWO shapes, so it gets a custom decoder:
/// - our own errors (404, 409): a string
/// - validation errors (422, from FastAPI): a list of
///   `{"loc": ["body", "rating"], "msg": "Input should be ..."}`
struct APIErrorDTO: Decodable, Sendable {
    enum Detail: Sendable {
        case message(String)
        case fieldErrors([FieldError])
    }

    struct FieldError: Decodable, Sendable {
        let loc: [LocationPart]
        let msg: String

        /// The last part of `loc` is the field name ("rating").
        var field: String? {
            if case .name(let name) = loc.last { return name }
            return nil
        }
    }

    /// `loc` mixes strings and numbers: ["body", "genres", 3].
    enum LocationPart: Decodable, Sendable {
        case name(String)
        case index(Int)

        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let name = try? container.decode(String.self) {
                self = .name(name)
            } else {
                self = .index(try container.decode(Int.self))
            }
        }
    }

    let detail: Detail?

    enum CodingKeys: String, CodingKey { case detail }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let text = try? container.decode(String.self, forKey: .detail) {
            detail = .message(text)
        } else if let list = try? container.decode([FieldError].self, forKey: .detail) {
            detail = .fieldErrors(list)
        } else {
            detail = nil
        }
    }
}
