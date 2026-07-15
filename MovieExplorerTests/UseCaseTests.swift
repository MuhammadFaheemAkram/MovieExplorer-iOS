//
//  UseCaseTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 15/07/2026.
//

import Testing
@testable import MovieExplorer

@Suite("GetTrendingMoviesUseCase")
struct GetTrendingMoviesUseCaseTests {

    @Test("returns the repository's movies")
    func returnsMovies() async throws {
        let repo = FakeMovieRepository()
        let movies = [Movie.fixture(id: 1), Movie.fixture(id: 2)]
        repo.trendingResult = .success(movies)
        let getTrending = GetTrendingMoviesUseCase(repository: repo)

        let result = try await getTrending()

        #expect(result == movies)
        #expect(repo.trendingCallCount == 1)
    }

    @Test("propagates repository errors")
    func propagatesError() async {
        let repo = FakeMovieRepository()
        repo.trendingResult = .failure(AppError.network)
        let getTrending = GetTrendingMoviesUseCase(repository: repo)

        do {
            _ = try await getTrending()
            Issue.record("Expected an error to be thrown")
        } catch {
            #expect(error as? AppError == .network)
        }
    }
}

@Suite("SearchMoviesUseCase")
struct SearchMoviesUseCaseTests {

    private var catalog: [Movie] {
        [
            .fixture(id: 1, title: "The Matrix"),
            .fixture(id: 2, title: "The Batman"),
            .fixture(id: 3, title: "Inception")
        ]
    }

    @Test("filters by title, case-insensitively")
    func filtersByTitle() async throws {
        let repo = FakeMovieRepository()
        repo.searchCatalog = catalog
        let search = SearchMoviesUseCase(repository: repo)

        let result = try await search(query: "the")

        #expect(result.map(\.id) == [1, 2])
        #expect(repo.lastSearchQuery == "the")
    }

    @Test("returns a single exact match")
    func singleMatch() async throws {
        let repo = FakeMovieRepository()
        repo.searchCatalog = catalog
        let search = SearchMoviesUseCase(repository: repo)

        let result = try await search(query: "inception")

        #expect(result.map(\.title) == ["Inception"])
    }

    @Test("returns no results and skips the repository for a blank query")
    func blankQuery() async throws {
        let repo = FakeMovieRepository()
        repo.searchCatalog = catalog
        let search = SearchMoviesUseCase(repository: repo)

        let result = try await search(query: "   ")

        #expect(result.isEmpty)
        #expect(repo.searchCallCount == 0)
    }
}
