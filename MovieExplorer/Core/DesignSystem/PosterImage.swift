//
//  PosterImage.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// `AsyncImage` wrapper with consistent loading and failure handling.
///
/// Centralizes poster rendering so every screen shows the same placeholder and
/// graceful fallback — including offline, where the app still works because the
/// movie *data* is bundled and only the remote image is unavailable. Fills
/// whatever frame the caller gives it, cropping to fit.
struct PosterImage: View {
    let url: URL?

    var body: some View {
        Rectangle()
            .fill(.quaternary)
            .overlay { content }
            .clipped()
    }

    @ViewBuilder
    private var content: some View {
        if let url {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .empty:
                    ProgressView()
                case .failure:
                    icon
                @unknown default:
                    icon
                }
            }
        } else {
            icon
        }
    }

    private var icon: some View {
        Image(systemName: "film")
            .font(.system(size: Theme.IconSize.medium))
            .foregroundStyle(Color.secondaryText)
    }
}
