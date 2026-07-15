//
//  ToggleFavoriteUseCaseTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 15/07/2026.
//

import Testing
@testable import MovieExplorer

/// Exercises the toggle use case end-to-end through the real repository and an
/// in-memory SwiftData store, confirming it adds then removes.
@Suite("ToggleFavoriteUseCase")
struct ToggleFavoriteUseCaseTests {

    @Test("adds a movie, then removes it on a second toggle")
    func addsThenRemoves() async throws {
        let store = FavoritesStore(modelContainer: PersistenceController.makeContainer(inMemory: true))
        let repository = MovieRepositoryImpl(service: FakeMovieService(), favoritesStore: store)
        let toggle = ToggleFavoriteUseCase(repository: repository)
        let movie = Movie.fixture(id: 1)

        try await toggle(movie)
        #expect(await store.isFavorite(id: 1) == true)

        try await toggle(movie)
        #expect(await store.isFavorite(id: 1) == false)
    }
}
