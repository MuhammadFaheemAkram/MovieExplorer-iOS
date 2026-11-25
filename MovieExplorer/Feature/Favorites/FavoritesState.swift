//
//  FavoritesState.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// UI state for the Favorites screen. There's no error case: favorites come from
/// the local SwiftData store, so the screen is either still loading its first
/// snapshot, empty, or showing movies — and it works fully offline.
enum FavoritesState: Equatable, Sendable {
    case loading
    case empty
    case loaded([Movie])
    /// API integration: the favorites are on the server, so loading can fail.
    case error(String)
}
