//
//  EmptyStateView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Reusable empty state.
///
/// Used both for genuinely empty data (e.g. "No favorites yet") and, during the
/// early build phases, as an informative placeholder for screens that aren't
/// implemented yet.
struct EmptyStateView: View {
    let icon: String
    let title: String
    var message: String?

    var body: some View {
        VStack(spacing: Theme.Spacing.small) {
            Image(systemName: icon)
                .font(.system(size: Theme.IconSize.large))
                .foregroundStyle(Color.secondaryText)
                .accessibilityHidden(true)

            Text(title)
                .font(.sectionTitle)
                .foregroundStyle(Color.primaryText)

            if let message {
                Text(message)
                    .font(.cardSubtitle)
                    .foregroundStyle(Color.secondaryText)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(Theme.Spacing.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    EmptyStateView(
        icon: "film.stack",
        title: "No Movies",
        message: "Movies you explore will show up here."
    )
}
