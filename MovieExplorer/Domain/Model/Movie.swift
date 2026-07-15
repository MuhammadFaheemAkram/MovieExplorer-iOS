//
//  Movie.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Domain model for a movie.
///
/// A plain value type kept deliberately separate from the network `MovieDTO` and
/// (from Phase 3) the SwiftData `@Model`. Features and view models depend only on
/// this type, so data-source details never leak into the UI. It's `Sendable` so
/// it can safely cross actor boundaries (service → repository → `@MainActor` view
/// model). `isFavorite` is `var` because it's derived from the favorites store
/// and overlaid onto otherwise-immutable movie data.
struct Movie: Identifiable, Sendable, Equatable {
    let id: Int
    let title: String
    let overview: String
    let posterURL: URL?
    let backdropURL: URL?
    let rating: Double
    let releaseYear: String
    let genres: [String]
    var isFavorite: Bool
}
