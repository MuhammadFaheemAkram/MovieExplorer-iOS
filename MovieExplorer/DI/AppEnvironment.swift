//
//  AppEnvironment.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Composition root.
///
/// The single place where concrete services, the SwiftData store, the settings
/// store, repositories, and use cases are constructed and wired together, then
/// handed to the UI through the SwiftUI environment. Keeping construction here
/// (never in views) is what makes the app testable: a test builds an
/// `AppEnvironment` from fake repositories and injects it. View-model factories
/// live here too, so views never assemble dependencies themselves.
@MainActor
@Observable
final class AppEnvironment {
    private let movieRepository: MovieRepository
    private let settingsRepository: SettingsRepository

    private let getTrendingMovies: GetTrendingMoviesUseCase
    private let searchMovies: SearchMoviesUseCase
    private let getMovieDetails: GetMovieDetailsUseCase
    private let observeFavorites: ObserveFavoritesUseCase
    private let toggleFavorite: ToggleFavoriteUseCase
    private let observeSettings: ObserveSettingsUseCase
    private let updateTheme: UpdateThemeUseCase
    private let updateLanguage: UpdateLanguageUseCase

    /// Production wiring: fake service + SwiftData favorites + UserDefaults settings.
    convenience init() {
        let container = PersistenceController.makeContainer()
        let favoritesStore = FavoritesStore(modelContainer: container)
        let movieRepository = MovieRepositoryImpl(service: FakeMovieService(), favoritesStore: favoritesStore)
        let settingsRepository = SettingsRepositoryImpl(store: SettingsStore())
        self.init(movieRepository: movieRepository, settingsRepository: settingsRepository)
    }

    /// Designated initializer. Tests and previews inject fake repositories here.
    init(movieRepository: MovieRepository, settingsRepository: SettingsRepository) {
        self.movieRepository = movieRepository
        self.settingsRepository = settingsRepository
        self.getTrendingMovies = GetTrendingMoviesUseCase(repository: movieRepository)
        self.searchMovies = SearchMoviesUseCase(repository: movieRepository)
        self.getMovieDetails = GetMovieDetailsUseCase(repository: movieRepository)
        self.observeFavorites = ObserveFavoritesUseCase(repository: movieRepository)
        self.toggleFavorite = ToggleFavoriteUseCase(repository: movieRepository)
        self.observeSettings = ObserveSettingsUseCase(repository: settingsRepository)
        self.updateTheme = UpdateThemeUseCase(repository: settingsRepository)
        self.updateLanguage = UpdateLanguageUseCase(repository: settingsRepository)
    }

    // MARK: - App-wide streams

    /// Used by `RootView` to drive `preferredColorScheme`.
    func observeAppSettings() -> AsyncStream<AppSettings> {
        observeSettings()
    }

    // MARK: - View model factories

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            getTrendingMovies: getTrendingMovies,
            observeFavorites: observeFavorites,
            toggleFavorite: toggleFavorite
        )
    }

    func makeSearchViewModel() -> SearchViewModel {
        SearchViewModel(searchMovies: searchMovies)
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

    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(
            observeSettings: observeSettings,
            updateTheme: updateTheme,
            updateLanguage: updateLanguage
        )
    }
}
