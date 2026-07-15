//
//  FavoriteMovieMapper.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Mapping between the SwiftData `FavoriteMovie` `@Model` and the domain `Movie`.
///
/// Living in the data layer keeps persistence details out of both the domain type
/// and the store's call sites. A `FavoriteMovie` is, by definition, a favorite —
/// so `toDomain()` always sets `isFavorite = true`.
extension FavoriteMovie {
    func toDomain() -> Movie {
        Movie(
            id: id,
            title: title,
            overview: overview,
            posterURL: posterURLString.flatMap { URL(string: $0) },
            backdropURL: backdropURLString.flatMap { URL(string: $0) },
            rating: rating,
            releaseYear: releaseYear,
            genres: genres,
            isFavorite: true
        )
    }
}

extension Movie {
    /// Builds a persistence model from a domain movie. The instance is created
    /// here but must be inserted into a `ModelContext` by the caller (the store).
    func toFavoriteMovie(dateAdded: Date) -> FavoriteMovie {
        FavoriteMovie(
            id: id,
            title: title,
            overview: overview,
            posterURLString: posterURL?.absoluteString,
            backdropURLString: backdropURL?.absoluteString,
            rating: rating,
            releaseYear: releaseYear,
            genres: genres,
            dateAdded: dateAdded
        )
    }
}
