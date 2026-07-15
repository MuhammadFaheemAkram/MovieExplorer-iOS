//
//  MovieDetailsViewModel.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
import Observation

/// Loads a single movie's details (by id from the navigation route) and keeps its
/// favorite state in sync with the store, so the heart is always correct even if
/// the movie is (un)favorited elsewhere.
@MainActor
@Observable
final class MovieDetailsViewModel {
    private(set) var state: MovieDetailsState = .loading

    private let movieID: Int
    private let getMovieDetails: GetMovieDetailsUseCase
    private let observeFavorites: ObserveFavoritesUseCase
    private let toggleFavorite: ToggleFavoriteUseCase
    private var favoriteIDs: Set<Int> = []

    init(
        movieID: Int,
        getMovieDetails: GetMovieDetailsUseCase,
        observeFavorites: ObserveFavoritesUseCase,
        toggleFavorite: ToggleFavoriteUseCase
    ) {
        self.movieID = movieID
        self.getMovieDetails = getMovieDetails
        self.observeFavorites = observeFavorites
        self.toggleFavorite = toggleFavorite
    }

    func load() async {
        state = .loading
        do {
            let movie = try await getMovieDetails(id: movieID)
            state = .loaded(applyingFavorite(to: movie))
        } catch {
            state = .error(Self.message(for: error))
        }
    }

    /// Long-running: keeps the loaded movie's `isFavorite` in step with the store.
    func observeFavoriteChanges() async {
        for await favorites in observeFavorites() {
            favoriteIDs = Set(favorites.map(\.id))
            if case .loaded(let movie) = state {
                state = .loaded(applyingFavorite(to: movie))
            }
        }
    }

    func toggleFavorite() async {
        guard case .loaded(let movie) = state else { return }
        try? await toggleFavorite(movie)
    }

    private func applyingFavorite(to movie: Movie) -> Movie {
        var movie = movie
        movie.isFavorite = favoriteIDs.contains(movie.id)
        return movie
    }

    private static func message(for error: Error) -> String {
        (error as? AppError)?.errorDescription ?? "Something went wrong. Please try again."
    }
}
