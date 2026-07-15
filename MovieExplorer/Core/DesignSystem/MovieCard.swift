//
//  MovieCard.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Grid card for the Home screen: poster with a rating badge and favorite toggle,
/// plus title and release year.
///
/// Interaction is delegated via closures (`onTap`, `onToggleFavorite`) so the card
/// carries no navigation or business logic and stays reusable. The favorite
/// button is an `overlay` (not nested inside the tap button) so the two tap
/// targets don't fight each other.
struct MovieCard: View {
    let movie: Movie
    var onTap: () -> Void
    var onToggleFavorite: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xSmall) {
                PosterImage(url: movie.posterURL)
                    .aspectRatio(2.0 / 3.0, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.medium))
                    .overlay(alignment: .topLeading) {
                        RatingBadge(rating: movie.rating)
                            .padding(Theme.Spacing.xSmall)
                    }

                Text(movie.title)
                    .font(.cardTitle)
                    .foregroundStyle(Color.primaryText)
                    .lineLimit(1)

                Text(movie.releaseYear)
                    .font(.metadata)
                    .foregroundStyle(Color.secondaryText)
            }
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            FavoriteButton(isFavorite: movie.isFavorite, action: onToggleFavorite)
                .padding(Theme.Spacing.small)
        }
    }
}
