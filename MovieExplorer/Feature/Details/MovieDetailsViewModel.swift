//
//  MovieDetailsViewModel.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class MovieDetailsViewModel {
    private(set) var state: MovieDetailsState = .loading
    /// API integration: Settings > Manage movies (shows Edit and Delete).
    private(set) var isMovieManagementEnabled = false
    private(set) var isDeleting = false
    /// A failed delete or favorite toggle, shown as an alert (the movie stays on screen).
    var actionErrorMessage: String?

    let movieID: Int
    private let getMovieDetails: GetMovieDetailsUseCase
    private let observeFavorites: ObserveFavoritesUseCase
    private let toggleFavorite: ToggleFavoriteUseCase
    private let deleteMovie: DeleteMovieUseCase
    private let observeCatalogChanges: ObserveCatalogChangesUseCase
    private let observeSettings: ObserveSettingsUseCase
    /// nil until the favorites list is known (then it overrides the server's flag).
    private var favoriteIDs: Set<Int>?

    init(
        movieID: Int,
        getMovieDetails: GetMovieDetailsUseCase,
        observeFavorites: ObserveFavoritesUseCase,
        toggleFavorite: ToggleFavoriteUseCase,
        deleteMovie: DeleteMovieUseCase,
        observeCatalogChanges: ObserveCatalogChangesUseCase,
        observeSettings: ObserveSettingsUseCase
    ) {
        self.movieID = movieID
        self.getMovieDetails = getMovieDetails
        self.observeFavorites = observeFavorites
        self.toggleFavorite = toggleFavorite
        self.deleteMovie = deleteMovie
        self.observeCatalogChanges = observeCatalogChanges
        self.observeSettings = observeSettings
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

    /// Long-running: keeps the loaded movie's `isFavorite` in step with the favorites list.
    func observeFavoriteChanges() async {
        for await favorites in observeFavorites() {
            favoriteIDs = Set(favorites.map(\.id))
            if case .loaded(let movie) = state {
                state = .loaded(applyingFavorite(to: movie))
            }
        }
    }

    /// API integration: after an edit (from the sheet on this screen, or
    /// anywhere else) show the server's new version.
    func observeCatalogChangesAndReload() async {
        for await _ in observeCatalogChanges() {
            guard case .loaded = state else { continue } // never "reload" a deleted movie
            if let movie = try? await getMovieDetails(id: movieID) {
                state = .loaded(applyingFavorite(to: movie))
            }
        }
    }

    func observeManagementSetting() async {
        for await settings in observeSettings() {
            isMovieManagementEnabled = settings.movieManagementEnabled
        }
    }

    func toggleFavorite() async {
        guard case .loaded(let movie) = state else { return }
        do {
            try await toggleFavorite(movie)
        } catch {
            actionErrorMessage = Self.message(for: error)
        }
    }

    /// Called after the user confirmed the dialog. On success the state
    /// becomes `.deleted` and the view goes back.
    func delete() async {
        guard case .loaded = state, !isDeleting else { return }
        isDeleting = true
        defer { isDeleting = false }
        do {
            try await deleteMovie(id: movieID)
            state = .deleted
        } catch {
            actionErrorMessage = Self.message(for: error)
        }
    }

    private func applyingFavorite(to movie: Movie) -> Movie {
        guard let favoriteIDs else { return movie }
        var movie = movie
        movie.isFavorite = favoriteIDs.contains(movie.id)
        return movie
    }

    private static func message(for error: Error) -> String {
        (error as? AppError)?.errorDescription ?? "Something went wrong. Please try again."
    }
}
