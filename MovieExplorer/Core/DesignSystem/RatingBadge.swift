//
//  RatingBadge.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Compact rating pill (star + score) shown over posters and in details.
struct RatingBadge: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "star.fill")
                .foregroundStyle(Color.ratingStar)
            Text(rating, format: .number.precision(.fractionLength(1)))
                .foregroundStyle(.white)
        }
        .font(.badge)
        .padding(.horizontal, Theme.Spacing.xSmall)
        .padding(.vertical, 3)
        .background(.black.opacity(0.55), in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rating \(rating.formatted(.number.precision(.fractionLength(1)))) out of 10")
    }
}
