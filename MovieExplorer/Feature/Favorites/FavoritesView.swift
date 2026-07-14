//
//  FavoritesView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Favorites tab (placeholder).
///
/// The SwiftData-backed favorites list (observed as the single source of truth,
/// with swipe-to-delete and offline support) is implemented in Phase 3.
struct FavoritesView: View {
    var body: some View {
        EmptyStateView(
            icon: "heart",
            title: "Favorites",
            message: "Movies you favorite will appear here."
        )
        .navigationTitle("Favorites")
    }
}

#Preview {
    NavigationStack { FavoritesView() }
}
