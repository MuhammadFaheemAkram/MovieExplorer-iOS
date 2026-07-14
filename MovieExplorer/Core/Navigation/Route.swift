//
//  Route.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Type-safe navigation destinations.
///
/// Using an enum instead of stringly-typed routes lets the compiler verify every
/// push and keeps `navigationDestination(for:)` exhaustive. `Details` is modelled
/// as a *pushed* route (`movieDetails`) so it can never accidentally become a tab
/// root. `Sendable` + `Hashable` so it can back a `NavigationStack` path.
enum Route: Hashable, Sendable {
    case movieDetails(id: Int)
}
