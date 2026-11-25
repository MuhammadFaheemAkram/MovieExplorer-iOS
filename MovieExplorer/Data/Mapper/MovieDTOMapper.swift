//
//  MovieDTOMapper.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Network `MovieDTO` -> domain `Movie`, and `MovieDraft` -> request body.
///
/// The mapping lives in the data layer, so neither the DTO nor the domain
/// type knows about the other.
extension MovieDTO {
    /// `isFavorite` defaults to what the server says; the favorites list can
    /// override it (a movie from `GET /favorites` is a favorite by definition).
    func toDomain(isFavorite: Bool? = nil) -> Movie {
        Movie(
            id: id,
            title: title,
            overview: overview,
            posterURL: URL(string: posterURL),
            backdropURL: URL(string: backdropURL),
            rating: rating,
            releaseYear: String(releaseYear),
            genres: genres,
            isFavorite: isFavorite ?? self.isFavorite
        )
    }
}

extension MovieDraft {
    func toRequestDTO() -> MovieRequestDTO {
        MovieRequestDTO(
            title: title,
            overview: overview,
            posterURL: posterURL,
            backdropURL: backdropURL,
            rating: rating,
            releaseYear: releaseYear,
            genres: genres
        )
    }
}
