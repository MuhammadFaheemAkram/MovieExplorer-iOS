//
//  UpdateMovieUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

struct UpdateMovieUseCase: Sendable {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    /// `PATCH /movies/{id}`.
    func callAsFunction(id: Int, _ draft: MovieDraft) async throws -> Movie {
        try await repository.updateMovie(id: id, draft)
    }
}
