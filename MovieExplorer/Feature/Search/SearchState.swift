//
//  SearchState.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Explicit UI state for the Search screen, covering the full lifecycle of a
/// debounced query: nothing typed yet, in-flight, results, a completed search with
/// no matches, and failure.
enum SearchState: Equatable, Sendable {
    case idle
    case loading
    case results([Movie])
    case noResults
    case error(String)
}
