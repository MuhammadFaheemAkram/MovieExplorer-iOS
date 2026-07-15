//
//  GenreChip.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Small pill used to display a movie genre on the details screen.
struct GenreChip: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.badge)
            .foregroundStyle(Color.primaryText)
            .padding(.horizontal, Theme.Spacing.small)
            .padding(.vertical, Theme.Spacing.xxSmall)
            .background(.quaternary, in: Capsule())
    }
}
