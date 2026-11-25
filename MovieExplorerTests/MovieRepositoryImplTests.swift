//
//  MovieRepositoryImplTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 25/11/2026.
//

import Testing
@testable import MovieExplorer

/// API integration: the real repository against an in-memory fake server.
@Suite("MovieRepositoryImpl")
struct MovieRepositoryImplTests {

    /// The first value of a stream (with a timeout, so a bug can't hang the suite).
    private func first<Value: Sendable>(_ stream: AsyncStream<Value>) async -> Value? {
        await withTaskGroup(of: Value?.self) { group in
            group.addTask {
                var iterator = stream.makeAsyncIterator()
                return await iterator.next()
            }
            group.addTask {
                try? await Task.sleep(for: .seconds(2))
                return nil
            }
            let value = await group.next() ?? nil
            group.cancelAll()
            return value
        }
    }

    @Test("trending also loads the favorites, so the hearts are right at once")
    func trendingLoadsFavorites() async throws {
        let service = FakeMovieService()
        _ = try await service.addFavorite(movieID: 2)
        let repository = MovieRepositoryImpl(service: service)

        let movies = try await repository.trendingMovies()

        #expect(movies.map(\.id) == [1, 2])
        #expect(movies.map(\.isFavorite) == [false, true]) // the server's flag
        #expect(await first(repository.observeFavorites())?.map(\.id) == [2])
    }

    @Test("no favorites are emitted before they're known")
    func favoritesWaitUntilKnown() async {
        let repository = MovieRepositoryImpl(service: FakeMovieService())

        #expect(await first(repository.observeFavorites()) == nil)
    }

    @Test("a new favorite goes first, like the server's order")
    func newFavoriteFirst() async throws {
        let service = FakeMovieService()
        let repository = MovieRepositoryImpl(service: service)
        try await repository.refreshFavorites()

        try await repository.toggleFavorite(.fixture(id: 1))
        try await repository.toggleFavorite(.fixture(id: 2, title: "Second"))

        #expect(await first(repository.observeFavorites())?.map(\.id) == [2, 1])
    }

    @Test("create, edit and delete each announce a catalog change")
    func writesAnnounceChanges() async throws {
        let repository = MovieRepositoryImpl(service: FakeMovieService())
        #expect(await first(repository.observeCatalogChanges()) == nil) // nothing changed yet

        let created = try await repository.createMovie(.fixture(title: "Brand New"))
        #expect(created.title == "Brand New")
        #expect(await first(repository.observeCatalogChanges()) == 1)

        _ = try await repository.updateMovie(id: created.id, .fixture(title: "Renamed"))
        try await repository.deleteMovie(id: created.id)
        #expect(await first(repository.observeCatalogChanges()) == 3)
    }

    @Test("deleting a favorite removes it from the favorites too (as the server does)")
    func deleteRemovesFavorite() async throws {
        let service = FakeMovieService()
        let repository = MovieRepositoryImpl(service: service)
        try await repository.refreshFavorites()
        try await repository.toggleFavorite(.fixture(id: 1))

        try await repository.deleteMovie(id: 1)

        #expect(await first(repository.observeFavorites()) == [])
        #expect(await service.favoriteIDs == [])
    }

    @Test("editing a favorite updates its copy in the favorites")
    func editUpdatesFavorite() async throws {
        let repository = MovieRepositoryImpl(service: FakeMovieService())
        try await repository.refreshFavorites()
        try await repository.toggleFavorite(.fixture(id: 1))

        _ = try await repository.updateMovie(id: 1, .fixture(title: "Renamed"))

        let favorites = await first(repository.observeFavorites())
        #expect(favorites?.map(\.title) == ["Renamed"])
        #expect(favorites?.first?.isFavorite == true)
    }
}
