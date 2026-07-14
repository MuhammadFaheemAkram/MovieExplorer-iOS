//
//  SearchView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Search tab (placeholder).
///
/// The `.searchable` field, debounced query and `SearchViewModel` states
/// (idle/loading/results/noResults/error) are implemented in Phase 4.
struct SearchView: View {
    var body: some View {
        EmptyStateView(
            icon: "magnifyingglass",
            title: "Search",
            message: "Search for a movie to get started."
        )
        .navigationTitle("Search")
    }
}

#Preview {
    NavigationStack { SearchView() }
}
