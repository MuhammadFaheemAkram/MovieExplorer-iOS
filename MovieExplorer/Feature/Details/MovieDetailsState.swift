//
//  MovieDetailsState.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

enum MovieDetailsState: Equatable, Sendable {
    case loading
    case loaded(Movie)
    case error(String)
    /// API integration: the movie was deleted from this screen; the view goes back.
    case deleted
}
