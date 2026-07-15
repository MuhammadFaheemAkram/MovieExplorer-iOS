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

    init(observeFavorites: ObserveFavoritesUseCase, toggleFavorite: ToggleFavoriteUseCase) {
        self.observeFavorites = observeFavorites
        self.toggleFavorite = toggleFavorite
    }

    /// Long-running: consumes the favorites stream until the view disappears.
    func observe() async {
        for await favorites in observeFavorites() {
            state = favorites.isEmpty ? .empty : .loaded(favorites)
        }
    }

    func remove(_ movie: Movie) async {
        // A movie shown here is always a favorite, so toggling removes it.
        try? await toggleFavorite(movie)
    }
}
