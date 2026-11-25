//
//  FavoritesView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Favorites tab: a live, offline list of favorited movies backed by SwiftData.
/// Supports swipe-to-delete and tapping through to details. Favorites are
/// re-observed on every appear so returning to the tab always shows the latest.
struct FavoritesView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(Router.self) private var router
    @State private var viewModel: FavoritesViewModel?

    var body: some View {
        content
            .navigationTitle("Favorites")
            .task {
                let viewModel = self.viewModel ?? environment.makeFavoritesViewModel()
                if self.viewModel == nil { self.viewModel = viewModel }
                // Listen first, then ask the server: the answer arrives through the stream.
                async let observed: Void = viewModel.observe()
                await viewModel.refresh()
                _ = await observed
            }
            .alert(
                "Something went wrong",
                isPresented: Binding(
                    get: { viewModel?.actionErrorMessage != nil },
                    set: { if !$0 { viewModel?.actionErrorMessage = nil } }
                ),
                actions: { Button("OK") {} },
                message: { Text(viewModel?.actionErrorMessage ?? "") }
            )
    }

    @ViewBuilder
    private var content: some View {
        if let viewModel {
            switch viewModel.state {
            case .loading:
                LoadingView()
            case .empty:
                EmptyStateView(
                    icon: "heart",
                    title: "No Favorites Yet",
                    message: "Movies you favorite are saved to the server and appear here."
                )
            case .error(let message):
                ErrorView(message: message) {
                    Task { await viewModel.refresh() }
                }
            case .loaded(let movies):
                List {
                    ForEach(movies) { movie in
                        Button {
                            router.push(.movieDetails(id: movie.id))
                        } label: {
                            MovieRow(movie: movie)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete { offsets in
                        let toRemove = offsets.map { movies[$0] }
                        Task {
                            for movie in toRemove { await viewModel.remove(movie) }
                        }
                    }
                }
                .listStyle(.plain)
                .refreshable { await viewModel.refresh(userInitiated: true) }
            }
        } else {
            LoadingView()
        }
    }
}
