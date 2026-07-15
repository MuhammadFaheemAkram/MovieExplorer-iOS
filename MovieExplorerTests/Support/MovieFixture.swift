//
//  MovieFixture.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
@testable import MovieExplorer

/// Test factory for domain `Movie` values. Keeping construction in one place
/// keeps the tests focused on behaviour rather than boilerplate.
extension Movie {
    static func fixture(
        id: Int = 1,
        title: String = "Test Movie",
        rating: Double = 7.5,
        releaseYear: String = "2024",
        genres: [String] = ["Drama"],
        isFavorite: Bool = false
    ) -> Movie {
        Movie(
            id: id,
            title: title,
            overview: "An overview.",
            posterURL: nil,
            backdropURL: nil,
            rating: rating,
            releaseYear: releaseYear,
            genres: genres,
            isFavorite: isFavorite
        )
    }
}
