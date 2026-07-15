//
//  FavoriteButton.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Heart toggle used on cards, rows and the details screen.
///
/// Purely presentational: it reports taps via `action` and reflects `isFavorite`,
/// holding no state of its own so the source of truth stays in the view model /
/// store.
struct FavoriteButton: View {
    let isFavorite: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.system(size: Theme.IconSize.small, weight: .semibold))
                .foregroundStyle(isFavorite ? Color.favorite : .white)
                .padding(7)
                .background(.black.opacity(0.4), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
    }
}
