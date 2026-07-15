//
//  AppEnvironment.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Composition root.
///
/// The single place where concrete services, the SwiftData store, repositories,
/// and use cases are constructed and wired together, then handed to the UI through
/// the SwiftUI environment. Keeping construction here (never in views) is what
/// makes the app testable: a test builds an `AppEnvironment` from a fake repository
/// and injects it. View-model factories live here too, so views never assemble
/// dependencies themselves.
@MainActor
@Observable
final class AppEnvironment {
    private let movieRepository: MovieRepository

    private let getTrendingMovies: GetTrendingMoviesUseCase
    private let searchMovies: SearchMoviesUseCase
    private let getMovieDetails: GetMovieDetailsUseCase
    private let observeFavorites: ObserveFavoritesUseCase
    private let toggleFavorite: ToggleFavoriteUseCase

    /// Production wiring: fake service + SwiftData favorites store → repository → use cases.
    convenience init() {
        let container = PersistenceController.makeContainer()
        let favoritesStore = FavoritesStore(modelContainer: container)
        let repository = MovieRepositoryImpl(service: FakeMovieService(), favoritesStore: favoritesStore)
        self.init(movieRepository: repository)
    }

    /// Designated initializer. Tests and previews inject a fake repository here.
    init(movieRepository: MovieRepository) {
        self.movieRepository = movieRepository
        self.getTrendingMovies = GetTrendingMoviesUseCase(repository: movieRepository)
        self.searchMovies = SearchMoviesUseCase(repository: movieRepository)
        self.getMovieDetails = GetMovieDetailsUseCase(repository: movieRepository)
        self.observeFavorites = ObserveFavoritesUseCase(repository: movieRepository)
        self.toggleFavorite = ToggleFavoriteUseCase(repository: movieRepository)
    }

    // MARK: - View model factories

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            getTrendingMovies: getTrendingMovies,
            observeFavorites: observeFavorites,
            toggleFavorite: toggleFavorite
        )
    }

    func makeFavoritesViewModel() -> FavoritesViewModel {
        FavoritesViewModel(observeFavorites: observeFavorites, toggleFavorite: toggleFavorite)
    }

    func makeMovieDetailsViewModel(movieID: Int) -> MovieDetailsViewModel {
        MovieDetailsViewModel(
            movieID: movieID,
            getMovieDetails: getMovieDetails,
            observeFavorites: observeFavorites,
            toggleFavorite: toggleFavorite
        )
    }
}
