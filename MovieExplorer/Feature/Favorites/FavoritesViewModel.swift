//
//  FavoritesViewModel.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
import Observation

/// Drives the Favorites screen by observing the SwiftData-backed favorites store.
///
/// It holds no favorites list of its own — it renders whatever the store's stream
/// emits, which keeps SwiftData the single source of truth. Removal simply toggles
/// the favorite off; the resulting store change flows back through the same stream.
@MainActor
@Observable
final class FavoritesViewModel {
    private(set) var state: FavoritesState = .loading

    private let observeFavorites: ObserveFavoritesUseCase
    private let toggleFavorite: ToggleFavoriteUseCase
    private let refreshFavorites: RefreshFavoritesUseCase
    /// A failed removal, shown as an alert (the list stays).
    var actionErrorMessage: String?

    init(
        observeFavorites: ObserveFavoritesUseCase,
        toggleFavorite: ToggleFavoriteUseCase,
        refreshFavorites: RefreshFavoritesUseCase
    ) {
        self.observeFavorites = observeFavorites
        self.toggleFavorite = toggleFavorite
        self.refreshFavorites = refreshFavorites
    }

    /// API integration: download the favorites (on appear and pull-to-refresh).
    ///
    /// A failure replaces the screen ONLY while nothing is known yet
    /// (`.loading`). If a list is already shown (even an empty one, known
    /// from earlier), it stays: the last known favorites beat an error
    /// screen. A pull-to-refresh that fails says so in an alert.
    func refresh(userInitiated: Bool = false) async {
        do {
            try await refreshFavorites()
        } catch is CancellationError {
            return
        } catch {
            let message = (error as? AppError)?.errorDescription ?? "Could not load favorites."
            if state == .loading {
                state = .error(message)
            } else if userInitiated {
                actionErrorMessage = message
            }
        }
    }

    /// Long-running: consumes the favorites stream until the view disappears.
    func observe() async {
        for await favorites in observeFavorites() {
            // A known list (from the server, now or earlier) replaces any error screen.
            state = favorites.isEmpty ? .empty : .loaded(favorites)
        }
    }

    func remove(_ movie: Movie) async {
        // A movie shown here is always a favorite, so toggling removes it (DELETE /favorites/{id}).
        do {
            try await toggleFavorite(movie)
        } catch {
            actionErrorMessage = (error as? AppError)?.errorDescription ?? "Could not remove the favorite."
        }
    }
}
