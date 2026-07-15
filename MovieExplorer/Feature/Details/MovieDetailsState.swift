//
//  MovieDetailsState.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// UI state for the movie details screen. Details can be (re)loaded from the fake
/// API, so loading and error are modelled explicitly alongside the loaded movie.
enum MovieDetailsState: Equatable, Sendable {
    case loading
    case loaded(Movie)
    case error(String)
}
