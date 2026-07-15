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
/// change it through intent methods. Favorite state is layered onto the trending
/// movies from the observed favorites stream, so the hearts on Home cards reflect
/// the SwiftData store (the single source of truth) and update live.
@MainActor
@Observable
final class HomeViewModel {
    private(set) var state: HomeState = .loading
    private(set) var isRefreshing = false
    private var favoriteIDs: Set<Int> = []

    private let getTrendingMovies: GetTrendingMoviesUseCase
    private let observeFavorites: ObserveFavoritesUseCase
    private let toggleFavoriteUseCase: ToggleFavoriteUseCase

    init(
        getTrendingMovies: GetTrendingMoviesUseCase,
        observeFavorites: ObserveFavoritesUseCase,
        toggleFavorite: ToggleFavoriteUseCase
    ) {
        self.getTrendingMovies = getTrendingMovies
        self.observeFavorites = observeFavorites
        self.toggleFavoriteUseCase = toggleFavorite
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

    /// Long-running: keeps `favoriteIDs` (and thus the cards) in sync with the store.
    func observeFavoriteChanges() async {
        for await favorites in observeFavorites() {
            favoriteIDs = Set(favorites.map(\.id))
            applyFavorites()
        }
    }

    func toggleFavorite(_ movie: Movie) async {
        // Persist through the store; the observed stream updates the UI.
        try? await toggleFavoriteUseCase(movie)
    }

    private func fetch(preservingContentOnError: Bool = false) async {
        do {
            let movies = try await getTrendingMovies().map(applyingFavorite)
            state = movies.isEmpty ? .empty : .loaded(movies)
        } catch {
            // On refresh, keep any movies already on screen instead of replacing
            // them with a full-screen error.
            if preservingContentOnError, case .loaded = state { return }
            state = .error(Self.message(for: error))
        }
    }

    private func applyFavorites() {
        guard case .loaded(let movies) = state else { return }
        state = .loaded(movies.map(applyingFavorite))
    }

    private func applyingFavorite(_ movie: Movie) -> Movie {
        var movie = movie
        movie.isFavorite = favoriteIDs.contains(movie.id)
        return movie
    }

    private static func message(for error: Error) -> String {
        (error as? AppError)?.errorDescription ?? "Something went wrong. Please try again."
    }
}
