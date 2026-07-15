//
//  GetMovieDetailsUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Loads a single movie's details by id.
struct GetMovieDetailsUseCase: Sendable {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func callAsFunction(id: Int) async throws -> Movie {
        try await repository.movieDetails(id: id)
    }
}
