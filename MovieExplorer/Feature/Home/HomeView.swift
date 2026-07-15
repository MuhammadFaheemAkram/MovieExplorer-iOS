//
//  HomeView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Home tab: a 2-column grid of trending movies with explicit loading / empty /
/// error states and pull-to-refresh. The view owns its view model but is
/// otherwise stateless — it renders `viewModel.state` and forwards taps as
/// intents (navigate, toggle favorite). Trending loads once; favorites are
/// (re-)observed on every appear so the hearts stay correct after a tab switch.
struct HomeView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(Router.self) private var router
    @State private var viewModel: HomeViewModel?

    private let columns = [
        GridItem(.flexible(), spacing: Theme.Spacing.medium),
        GridItem(.flexible(), spacing: Theme.Spacing.medium)
    ]

    var body: some View {
        content
            .navigationTitle("Trending")
            .task {
                if let viewModel {
                    await viewModel.observeFavoriteChanges()
                } else {
                    let viewModel = environment.makeHomeViewModel()
                    self.viewModel = viewModel
                    async let loaded: Void = viewModel.load()
                    async let observed: Void = viewModel.observeFavoriteChanges()
                    _ = await (loaded, observed)
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if let viewModel {
            switch viewModel.state {
            case .loading:
                LoadingView(message: "Loading trending movies…")
            case .empty:
                EmptyStateView(
                    icon: "film.stack",
                    title: "No Movies",
                    message: "There are no trending movies right now."
                )
            case .error(let message):
                ErrorView(message: message) {
                    Task { await viewModel.load() }
                }
            case .loaded(let movies):
                grid(of: movies, viewModel: viewModel)
            }
        } else {
            LoadingView()
        }
    }

    private func grid(of movies: [Movie], viewModel: HomeViewModel) -> some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.large) {
                ForEach(movies) { movie in
                    MovieCard(
                        movie: movie,
                        onTap: { router.push(.movieDetails(id: movie.id)) },
                        onToggleFavorite: { Task { await viewModel.toggleFavorite(movie) } }
                    )
                }
            }
            .padding(Theme.Spacing.medium)
        }
        .refreshable { await viewModel.refresh() }
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .environment(AppEnvironment())
            .environment(Router())
    }
}
