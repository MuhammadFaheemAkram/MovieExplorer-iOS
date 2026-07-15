//
//  FavoriteMovie.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
import SwiftData

/// SwiftData persistence model for a favorited movie.
///
/// Kept separate from the domain `Movie` (and the network `MovieDTO`): this is a
/// reference type tied to a `ModelContext`, so it must never leak into features.
/// The full movie payload is stored so the Favorites screen works fully offline.
/// URLs are persisted as strings to keep the schema simple and the mapping explicit.
@Model
final class FavoriteMovie {
    var id: Int
    var title: String
    var overview: String
    var posterURLString: String?
    var backdropURLString: String?
    var rating: Double
    var releaseYear: String
    var genres: [String]
    var dateAdded: Date

    init(
        id: Int,
        title: String,
        overview: String,
        posterURLString: String?,
        backdropURLString: String?,
        rating: Double,
        releaseYear: String,
        genres: [String],
        dateAdded: Date
    ) {
        self.id = id
        self.title = title
        self.overview = overview
        self.posterURLString = posterURLString
        self.backdropURLString = backdropURLString
        self.rating = rating
        self.releaseYear = releaseYear
        self.genres = genres
        self.dateAdded = dateAdded
    }
}
