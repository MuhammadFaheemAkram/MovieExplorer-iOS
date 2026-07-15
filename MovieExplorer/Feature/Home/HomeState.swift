//
//  HomeState.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Explicit UI state for the Home screen.
///
/// Modelling loading / empty / loaded / error as a single enum makes the view a
/// pure function of state and prevents impossible combinations (e.g. "loading"
/// and "error" showing at once).
enum HomeState: Equatable, Sendable {
    case loading
    case empty
    case loaded([Movie])
    case error(String)
}
