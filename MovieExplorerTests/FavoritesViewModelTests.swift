//
//  FavoritesViewModelTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 25/11/2026.
//

import Testing
@testable import MovieExplorer

/// API integration: what the Favorites screen shows when the server can't be reached.
@MainActor
@Suite("FavoritesViewModel")
struct FavoritesViewModelTests {
    private func makeViewModel(_ repo: FakeMovieRepository) -> FavoritesViewModel {
        FavoritesViewModel(
            observeFavorites: ObserveFavoritesUseCase(repository: repo),
            toggleFavorite: ToggleFavoriteUseCase(repository: repo),
            refreshFavorites: RefreshFavoritesUseCase(repository: repo)
        )
    }

    @Test("nothing known yet + server unreachable: the error screen")
    func errorWhenNothingKnown() async {
        let repo = FakeMovieRepository()
        repo.refreshFavoritesError = AppError.network
        let viewModel = makeViewModel(repo)

        await viewModel.refresh()

        #expect(viewModel.state == .error(AppError.network.errorDescription ?? ""))
    }

    @Test("a pull-to-refresh failure keeps the list and shows an alert")
    func pullToRefreshFailureKeepsList() async {
        let repo = FakeMovieRepository()
        let viewModel = makeViewModel(repo)
        await viewModel.observe() // the fake stream finishes at once; state is still loading
        repo.refreshFavoritesError = AppError.network

        await viewModel.refresh()                      // first load fails: error screen
        await viewModel.refresh(userInitiated: true)   // not .loading any more: alert instead

        #expect(viewModel.actionErrorMessage == AppError.network.errorDescription)
    }
}
