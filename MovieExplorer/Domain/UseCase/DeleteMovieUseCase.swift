//
//  DeleteMovieUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

struct DeleteMovieUseCase: Sendable {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    /// `DELETE /movies/{id}`.
    func callAsFunction(id: Int) async throws {
        try await repository.deleteMovie(id: id)
    }
}
