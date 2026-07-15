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
    @State private var viewModel: MovieDetailsViewModel?
    let movieID: Int

    var body: some View {
        content
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                guard viewModel == nil else { return }
                let viewModel = environment.makeMovieDetailsViewModel(movieID: movieID)
                self.viewModel = viewModel
                async let loaded: Void = viewModel.load()
                async let observed: Void = viewModel.observeFavoriteChanges()
                _ = await (loaded, observed)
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
