//
//  MovieRow.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Horizontal list row (poster thumbnail + title/year + rating) used by the
/// Favorites list and, later, search results.
struct MovieRow: View {
    let movie: Movie

    var body: some View {
        HStack(spacing: Theme.Spacing.small) {
            PosterImage(url: movie.posterURL)
                .frame(width: 46, height: 69)
                .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.small))

            VStack(alignment: .leading, spacing: Theme.Spacing.xxSmall) {
                Text(movie.title)
                    .font(.cardTitle)
                    .foregroundStyle(Color.primaryText)
                    .lineLimit(1)
                Text(movie.releaseYear)
                    .font(.metadata)
                    .foregroundStyle(Color.secondaryText)
            }

            Spacer(minLength: Theme.Spacing.small)

            RatingBadge(rating: movie.rating)
        }
        .padding(.vertical, Theme.Spacing.xxSmall)
        .contentShape(Rectangle())
    }
}
