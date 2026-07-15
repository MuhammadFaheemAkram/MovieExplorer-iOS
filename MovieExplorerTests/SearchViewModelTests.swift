//
//  SearchViewModelTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 15/07/2026.
//

import Testing
@testable import MovieExplorer

@MainActor
@Suite("SearchViewModel")
struct SearchViewModelTests {

    private func makeViewModel(_ repo: FakeMovieRepository) -> SearchViewModel {
        // Tiny debounce so the tests don't wait ~300ms each.
        SearchViewModel(searchMovies: SearchMoviesUseCase(repository: repo), debounceMilliseconds: 10)
    }

    @Test("a blank query is idle immediately, without searching")
    func blankIsIdle() async {
        let repo = FakeMovieRepository()
        let viewModel = makeViewModel(repo)

        viewModel.queryChanged("   ")

        #expect(viewModel.state == .idle)
    }

    @Test("a matching query debounces to results")
    func producesResults() async throws {
        let repo = FakeMovieRepository()
        repo.searchCatalog = [.fixture(id: 1, title: "The Matrix"), .fixture(id: 2, title: "Inception")]
        let viewModel = makeViewModel(repo)

        viewModel.queryChanged("matrix")
        try await Task.sleep(for: .milliseconds(400))

        #expect(viewModel.state == .results([.fixture(id: 1, title: "The Matrix")]))
    }

    @Test("a non-matching query debounces to no-results")
    func producesNoResults() async throws {
        let repo = FakeMovieRepository()
        repo.searchCatalog = [.fixture(id: 1, title: "The Matrix")]
        let viewModel = makeViewModel(repo)

        viewModel.queryChanged("zzzzz")
        try await Task.sleep(for: .milliseconds(400))

        #expect(viewModel.state == .noResults)
    }
}
