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
                await viewModel.observe()
            }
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
                    message: "Movies you favorite will appear here — and stay available offline."
                )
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
            }
        } else {
            LoadingView()
        }
    }
}
