//
//  MovieDTO.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Data-transfer object mirroring the (fake) network JSON.
///
/// Lives in the networking layer and is `Codable`. `CodingKeys` map the JSON's
/// snake_case keys to Swift camelCase. It is mapped to the domain `Movie` by
/// `toDomain()`, so JSON shapes and key names never reach the UI — and a real
/// `URLSession` client would decode this exact type, so swapping the fake
/// service for a live one requires no change here.
struct MovieDTO: Codable, Sendable, Equatable {
    let id: Int
    let title: String
    let overview: String
    let posterURL: String?
    let backdropURL: String?
    let voteAverage: Double
    let releaseDate: String
    let genres: [String]

    enum CodingKeys: String, CodingKey {
        case id, title, overview, genres
        case posterURL = "poster_url"
        case backdropURL = "backdrop_url"
        case voteAverage = "vote_average"
        case releaseDate = "release_date"
    }
}
