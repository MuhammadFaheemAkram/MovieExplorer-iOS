//
//  HomeViewModel.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
import Observation

/// Home screen view model.
///
/// `@MainActor` because it drives UI; `@Observable` so SwiftUI re-renders when
/// state changes. State is `private(set)` — the view renders it but can only
/// change it through intent methods (`load` / `refresh` / `toggleFavorite`),
/// which keeps business logic out of the view.
@MainActor
@Observable
final class HomeViewModel {
    private(set) var state: HomeState = .loading
    private(set) var isRefreshing = false

    private let getTrendingMovies: GetTrendingMoviesUseCase

    init(getTrendingMovies: GetTrendingMoviesUseCase) {
        self.getTrendingMovies = getTrendingMovies
    }

    func load() async {
        state = .loading
        await fetch()
    }

    func refresh() async {
        isRefreshing = true
        defer { isRefreshing = false }
        await fetch(preservingContentOnError: true)
    }

    /// Phase 2: optimistic, in-memory toggle for immediate feedback. Phase 3
    /// routes this through a `ToggleFavoriteUseCase`, with SwiftData as the
    /// single source of truth for favorite state.
    func toggleFavorite(_ movie: Movie) async {
        guard case .loaded(var movies) = state,
              let index = movies.firstIndex(where: { $0.id == movie.id }) else { return }
        movies[index].isFavorite.toggle()
        state = .loaded(movies)
    }

    private func fetch(preservingContentOnError: Bool = false) async {
        do {
            let movies = try await getTrendingMovies()
            state = movies.isEmpty ? .empty : .loaded(movies)
        } catch {
            // On refresh, keep any movies already on screen instead of replacing
            // them with a full-screen error.
            if preservingContentOnError, case .loaded = state { return }
            state = .error(Self.message(for: error))
        }
    }

    private static func message(for error: Error) -> String {
        (error as? AppError)?.errorDescription ?? "Something went wrong. Please try again."
    }
}
