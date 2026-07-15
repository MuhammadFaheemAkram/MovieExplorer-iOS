//
//  MovieDTOMapper.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Maps a network `MovieDTO` into the domain `Movie`.
///
/// The mapping lives in the data layer (not on the DTO or the domain type) so
/// each model stays ignorant of the others. `isFavorite` is passed in by the
/// repository because favorite state is owned by the local store (SwiftData),
/// never by the network response.
extension MovieDTO {
    func toDomain(isFavorite: Bool = false) -> Movie {
        Movie(
            id: id,
            title: title,
            overview: overview,
            posterURL: posterURL.flatMap { URL(string: $0) },
            backdropURL: backdropURL.flatMap { URL(string: $0) },
            rating: voteAverage,
            releaseYear: String(releaseDate.prefix(4)),
            genres: genres,
            isFavorite: isFavorite
        )
    }
}
