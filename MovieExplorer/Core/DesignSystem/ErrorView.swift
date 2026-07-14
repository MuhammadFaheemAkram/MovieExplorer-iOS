//
//  ErrorView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Reusable error state with an optional retry action.
///
/// Screens map their own errors to a plain message string and hand recovery back
/// to the caller via `retry`, keeping this component free of any business logic.
struct ErrorView: View {
    let message: String
    var retry: (() -> Void)?

    var body: some View {
        VStack(spacing: Theme.Spacing.small) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: Theme.IconSize.large))
                .foregroundStyle(Color.warning)
                .accessibilityHidden(true)

            Text("Something went wrong")
                .font(.sectionTitle)
                .foregroundStyle(Color.primaryText)

            Text(message)
                .font(.cardSubtitle)
                .foregroundStyle(Color.secondaryText)
                .multilineTextAlignment(.center)

            if let retry {
                Button("Try Again", action: retry)
                    .buttonStyle(.borderedProminent)
                    .padding(.top, Theme.Spacing.xSmall)
            }
        }
        .padding(Theme.Spacing.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ErrorView(message: AppError.network.errorDescription ?? "Error") {}
}
