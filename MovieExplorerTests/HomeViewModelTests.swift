//
//  HomeViewModelTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 15/07/2026.
//

import Testing
@testable import MovieExplorer

@MainActor
@Suite("HomeViewModel")
struct HomeViewModelTests {

    private func makeViewModel(_ repo: FakeMovieRepository) -> HomeViewModel {
        HomeViewModel(getTrendingMovies: GetTrendingMoviesUseCase(repository: repo))
    }

    @Test("load: loading → loaded on success")
    func loadSuccess() async {
        let repo = FakeMovieRepository()
        let movies = [Movie.fixture(id: 1), Movie.fixture(id: 2)]
        repo.trendingResult = .success(movies)
        let viewModel = makeViewModel(repo)

        await viewModel.load()

        #expect(viewModel.state == .loaded(movies))
    }

    @Test("load: loading → empty when there are no movies")
    func loadEmpty() async {
        let repo = FakeMovieRepository()
        repo.trendingResult = .success([])
        let viewModel = makeViewModel(repo)

        await viewModel.load()

        #expect(viewModel.state == .empty)
    }

    @Test("load: loading → error on failure")
    func loadError() async {
        let repo = FakeMovieRepository()
        repo.trendingResult = .failure(AppError.network)
        let viewModel = makeViewModel(repo)

        await viewModel.load()

        #expect(viewModel.state == .error(AppError.network.errorDescription ?? ""))
    }

    @Test("toggleFavorite flips the movie in the loaded state")
    func toggleFavorite() async {
        let repo = FakeMovieRepository()
        let movie = Movie.fixture(id: 1, isFavorite: false)
        repo.trendingResult = .success([movie])
        let viewModel = makeViewModel(repo)
        await viewModel.load()

        await viewModel.toggleFavorite(movie)

        guard case .loaded(let movies) = viewModel.state else {
            Issue.record("Expected loaded state")
            return
        }
        #expect(movies.first?.isFavorite == true)
    }
}
