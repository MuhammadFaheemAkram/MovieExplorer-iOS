//
//  MovieDetailsView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Movie details: a backdrop hero, title, rating, year, genre chips, a favorite
/// toggle (persisted to SwiftData), and the overview. Receives only the movie id
/// via the route and loads the rest through its view model.
struct MovieDetailsView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: MovieDetailsViewModel?
    @State private var isEditing = false
    @State private var isConfirmingDelete = false
    let movieID: Int

    var body: some View {
        content
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { managementMenu }
            .sheet(isPresented: $isEditing) {
                // The view model reloads by itself: an edit is a catalog change.
                MovieFormView(mode: .edit(movieID: movieID))
            }
            .confirmationDialog(
                "Delete this movie?",
                isPresented: $isConfirmingDelete,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    Task { await viewModel?.delete() }
                }
            } message: {
                Text("It is removed from the server for everyone, together with its favorite.")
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
            .onChange(of: viewModel?.state) { _, state in
                if state == .deleted { dismiss() }
            }
            .task {
                let isFirstAppearance = viewModel == nil
                let viewModel = self.viewModel ?? environment.makeMovieDetailsViewModel(movieID: movieID)
                self.viewModel = viewModel
                async let favorites: Void = viewModel.observeFavoriteChanges()
                async let catalog: Void = viewModel.observeCatalogChangesAndReload()
                async let setting: Void = viewModel.observeManagementSetting()
                if isFirstAppearance { await viewModel.load() }
                _ = await (favorites, catalog, setting)
            }
    }

    /// API integration: Edit and Delete, only with Settings > Manage movies on.
    @ToolbarContentBuilder
    private var managementMenu: some ToolbarContent {
        if let viewModel, viewModel.isMovieManagementEnabled, case .loaded = viewModel.state {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        isEditing = true
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        isConfirmingDelete = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    if viewModel.isDeleting {
                        ProgressView()
                    } else {
                        Label("Manage", systemImage: "ellipsis.circle")
                    }
                }
                .accessibilityIdentifier("details.manage")
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let viewModel {
            switch viewModel.state {
            case .loading:
                LoadingView()
            case .error(let message):
                ErrorView(message: message) {
                    Task { await viewModel.load() }
                }
            case .loaded(let movie):
                details(for: movie, viewModel: viewModel)
            case .deleted:
                LoadingView() // only for the moment before the screen closes
            }
        } else {
            LoadingView()
        }
    }

    private func details(for movie: Movie, viewModel: MovieDetailsViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
                PosterImage(url: movie.backdropURL ?? movie.posterURL)
                    .aspectRatio(16.0 / 9.0, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.large))

                VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                    Text(movie.title)
                        .font(.screenTitle)
                        .foregroundStyle(Color.primaryText)

                    HStack(spacing: Theme.Spacing.small) {
                        RatingBadge(rating: movie.rating)
                        Text(movie.releaseYear)
                            .font(.cardSubtitle)
                            .foregroundStyle(Color.secondaryText)
                    }

                    if !movie.genres.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: Theme.Spacing.xSmall) {
                                ForEach(movie.genres, id: \.self) { GenreChip(title: $0) }
                            }
                        }
                    }

                    Button {
                        Task { await viewModel.toggleFavorite() }
                    } label: {
                        Label(
                            movie.isFavorite ? "In Favorites" : "Add to Favorites",
                            systemImage: movie.isFavorite ? "heart.fill" : "heart"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(movie.isFavorite ? Color.favorite : Color.accent)
                    .padding(.top, Theme.Spacing.xSmall)

                    Text("Overview")
                        .font(.sectionTitle)
                        .foregroundStyle(Color.primaryText)
                        .padding(.top, Theme.Spacing.xSmall)
                    Text(movie.overview)
                        .font(.body)
                        .foregroundStyle(Color.secondaryText)
                }
                .padding(.horizontal, Theme.Spacing.medium)
            }
            .padding(.bottom, Theme.Spacing.large)
        }
    }
}
