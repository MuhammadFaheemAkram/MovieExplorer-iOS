//
//  MovieDetailsViewModelTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 15/07/2026.
//

import Testing
@testable import MovieExplorer

@MainActor
@Suite("MovieDetailsViewModel")
struct MovieDetailsViewModelTests {

    private func makeViewModel(id: Int, repo: FakeMovieRepository) -> MovieDetailsViewModel {
        MovieDetailsViewModel(
            movieID: id,
            getMovieDetails: GetMovieDetailsUseCase(repository: repo),
            observeFavorites: ObserveFavoritesUseCase(repository: repo),
            toggleFavorite: ToggleFavoriteUseCase(repository: repo)
        )
    }

    @Test("load: loading → loaded on success")
    func loadSuccess() async {
        let repo = FakeMovieRepository()
        let movie = Movie.fixture(id: 5, title: "Five")
        repo.detailsResult = .success(movie)
        let viewModel = makeViewModel(id: 5, repo: repo)

        await viewModel.load()

        #expect(viewModel.state == .loaded(movie))
    }

    @Test("load: loading → error on failure")
    func loadError() async {
        let repo = FakeMovieRepository()
        repo.detailsResult = .failure(AppError.notFound)
        let viewModel = makeViewModel(id: 99, repo: repo)

        await viewModel.load()

        guard case .error = viewModel.state else {
            Issue.record("Expected error state")
            return
        }
    }
}
