//
//  CreateMovieUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

struct CreateMovieUseCase: Sendable {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    /// `POST /movies`. Throws `AppError.server` with the API's message, e.g. a 409 duplicate.
    func callAsFunction(_ draft: MovieDraft) async throws -> Movie {
        try await repository.createMovie(draft)
    }
}
