//
//  ToggleFavoriteUseCaseTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 15/07/2026.
//

import Testing
@testable import MovieExplorer

/// API integration: toggling goes to the SERVER (PUT / DELETE /favorites/{id});
/// the movie's visible `isFavorite` decides which one.
@Suite("ToggleFavoriteUseCase")
struct ToggleFavoriteUseCaseTests {
    @Test("adds a movie, then removes it on a second toggle")
    func addsThenRemoves() async throws {
        let service = FakeMovieService()
        let repository = MovieRepositoryImpl(service: service)
        let toggle = ToggleFavoriteUseCase(repository: repository)

        try await toggle(.fixture(id: 1, isFavorite: false))
        #expect(await service.favoriteIDs == [1])
        #expect(await repository.isFavorite(id: 1) == true)

        try await toggle(.fixture(id: 1, isFavorite: true))
        #expect(await service.favoriteIDs == [])
        #expect(await repository.isFavorite(id: 1) == false)
        #expect(await service.requestLog == ["PUT favorites/1", "DELETE favorites/1"])
    }
}
