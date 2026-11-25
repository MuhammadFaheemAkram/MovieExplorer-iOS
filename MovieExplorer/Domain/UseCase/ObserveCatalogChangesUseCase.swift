//
//  ObserveCatalogChangesUseCase.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

/// Emits after every create / edit / delete, so a screen can reload its movies.
struct ObserveCatalogChangesUseCase: Sendable {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }

    func callAsFunction() -> AsyncStream<Int> {
        repository.observeCatalogChanges()
    }
}
