//
//  AppEnvironment.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Composition root.
///
/// This is the single place where concrete services, repositories and use cases
/// are constructed and wired together, then handed to the UI through the SwiftUI
/// environment. Keeping construction here (never in views) is what makes the app
/// testable: a test simply builds an `AppEnvironment` from fakes and injects it.
///
/// Wiring is intentionally empty in Phase 1 — the data and domain types it will
/// assemble arrive in later phases. It's a reference type so a single shared
/// instance flows through `@Environment`, and `@MainActor` because it vends
/// UI-facing dependencies.
@MainActor
@Observable
final class AppEnvironment {
    // Dependencies are added here in later phases, following the flow
    // services → repositories → use cases. For example (Phase 2+):
    //
    //   let movieService: MovieService
    //   let movieRepository: MovieRepository
    //   let getTrendingMovies: GetTrendingMoviesUseCase
    //
    // and view models will be created from these.

    init() {}
}
