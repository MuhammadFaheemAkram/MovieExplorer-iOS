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
    @State private var isAddingMovie = false

    private let columns = [
        GridItem(.flexible(), spacing: Theme.Spacing.medium),
        GridItem(.flexible(), spacing: Theme.Spacing.medium)
    ]

    var body: some View {
        content
            .navigationTitle("Trending")
            .toolbar {
                if viewModel?.isMovieManagementEnabled == true {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            isAddingMovie = true
                        } label: {
                            Label("Add Movie", systemImage: "plus")
                        }
                        .accessibilityIdentifier("home.addMovie")
                    }
                }
            }
            .sheet(isPresented: $isAddingMovie) {
                MovieFormView(mode: .add) { created in
                    // Show the new movie straight away, as the Android app does.
                    router.push(.movieDetails(id: created.id))
                }
            }
            .task {
                let isFirstAppearance = viewModel == nil
                let viewModel = self.viewModel ?? environment.makeHomeViewModel()
                self.viewModel = viewModel
                // These observations end when the view disappears and start
                // again when it comes back; only the first load is one-off.
                async let favorites: Void = viewModel.observeFavoriteChanges()
                async let catalog: Void = viewModel.observeCatalogChangesAndReload()
                async let setting: Void = viewModel.observeManagementSetting()
                if isFirstAppearance { await viewModel.load() }
                _ = await (favorites, catalog, setting)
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
