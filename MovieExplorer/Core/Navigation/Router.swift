//
//  Router.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Per-tab navigation state.
///
/// Each tab owns its own `Router` so its `NavigationStack` keeps an independent
/// back stack. It's `@MainActor` because it drives UI, and `@Observable` so
/// SwiftUI re-renders (and the bound `NavigationStack` updates) whenever `path`
/// changes. Exposing intent methods (`push`/`pop`) keeps navigation logic out of
/// the views themselves.
@MainActor
@Observable
final class Router {
    /// The navigation path bound to a `NavigationStack`.
    var path: [Route] = []

    func push(_ route: Route) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }
}
