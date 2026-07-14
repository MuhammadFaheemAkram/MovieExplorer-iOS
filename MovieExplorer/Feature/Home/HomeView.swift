//
//  HomeView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Home tab (placeholder).
///
/// The trending grid, `HomeViewModel` and its loading/empty/error states are
/// implemented in Phase 2. For now this establishes the screen and its title so
/// the tab shell is navigable end-to-end.
struct HomeView: View {
    var body: some View {
        EmptyStateView(
            icon: "film.stack",
            title: "Trending",
            message: "Trending movies will appear here."
        )
        .navigationTitle("Trending")
    }
}

#Preview {
    NavigationStack { HomeView() }
}
