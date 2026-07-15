//
//  AppEnvironment.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Composition root.
///
/// The single place where concrete services, repositories and use cases are
/// constructed and wired together, then handed to the UI through the SwiftUI
/// environment. Keeping construction here (never in views) is what makes the app
/// testable: a test builds an `AppEnvironment` from a fake repository and injects
/// it. View-model factories live here too, so views never assemble dependencies
/// themselves.
///
/// It's a reference type so one shared instance flows through `@Environment`, and
/// `@MainActor` because it vends UI-facing dependencies.
@MainActor
@Observable
final class AppEnvironment {
    private let movieRepository: MovieRepository

    private let getTrendingMovies: GetTrendingMoviesUseCase
    private let searchMovies: SearchMoviesUseCase
    private let getMovieDetails: GetMovieDetailsUseCase

    /// Production wiring: fake service → repository → use cases.
    convenience init() {
        self.init(movieRepository: MovieRepositoryImpl(service: FakeMovieService()))
    }

    /// Designated initializer. Tests and previews inject a fake repository here.
    init(movieRepository: MovieRepository) {
        self.movieRepository = movieRepository
        self.getTrendingMovies = GetTrendingMoviesUseCase(repository: movieRepository)
        self.searchMovies = SearchMoviesUseCase(repository: movieRepository)
        self.getMovieDetails = GetMovieDetailsUseCase(repository: movieRepository)
    }

    // MARK: - View model factories

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(getTrendingMovies: getTrendingMovies)
    }
}
