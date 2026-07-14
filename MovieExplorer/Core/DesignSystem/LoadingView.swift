//
//  LoadingView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Reusable loading state.
///
/// Every screen renders the same "loading" treatment, so a future change (e.g.
/// swapping the spinner for shimmer placeholders) happens in exactly one file.
struct LoadingView: View {
    var message: String = "Loading…"

    var body: some View {
        VStack(spacing: Theme.Spacing.medium) {
            ProgressView()
                .controlSize(.large)
            Text(message)
                .font(.cardSubtitle)
                .foregroundStyle(Color.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message)
    }
}

#Preview {
    LoadingView()
}
