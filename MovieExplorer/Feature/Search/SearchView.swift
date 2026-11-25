//
//  SearchView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Search tab: a `.searchable` field with a debounced query and explicit
/// idle / loading / results / no-results / error states. Rows push to Details.
struct SearchView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(Router.self) private var router
    @State private var viewModel: SearchViewModel?

    var body: some View {
        content
            .navigationTitle("Search")
            .searchable(text: queryBinding, prompt: "Search movies")
            .task {
                // The Combine debounce lives in the view model, so it's created once.
                let viewModel = self.viewModel ?? environment.makeSearchViewModel()
                if self.viewModel == nil { self.viewModel = viewModel }
                // API integration: re-run the search after an add / edit / delete.
                await viewModel.observeCatalogChangesAndSearchAgain()
            }
    }

    private var queryBinding: Binding<String> {
        Binding(
            get: { viewModel?.query ?? "" },
            set: { viewModel?.queryChanged($0) }
        )
    }

    @ViewBuilder
    private var content: some View {
        if let viewModel {
            switch viewModel.state {
            case .idle:
                EmptyStateView(
                    icon: "magnifyingglass",
                    title: "Search Movies",
                    message: "Find a movie by title or genre."
                )
            case .loading:
                LoadingView()
            case .results(let movies):
                List {
                    ForEach(movies) { movie in
                        Button {
                            router.push(.movieDetails(id: movie.id))
                        } label: {
                            MovieRow(movie: movie)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.plain)
            case .noResults:
                EmptyStateView(
                    icon: "questionmark.circle",
                    title: "No Results",
                    message: "No movies match that search."
                )
            case .error(let message):
                ErrorView(message: message) {
                    viewModel.queryChanged(viewModel.query)
                }
            }
        } else {
            EmptyStateView(
                icon: "magnifyingglass",
                title: "Search Movies",
                message: "Find a movie by title."
            )
        }
    }
}
