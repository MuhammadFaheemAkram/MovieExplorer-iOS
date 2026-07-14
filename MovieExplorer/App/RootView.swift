//
//  RootView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Hosts the app's four tabs.
///
/// Each tab embeds its own `NavigationStack` bound to a dedicated `Router`, so
/// navigation state is isolated per tab (a push in Home never affects Search).
/// The shared `Route` destination is installed once per stack; `movieDetails`
/// resolves to a placeholder until the Details screen ships in Phase 3.
struct RootView: View {
    @State private var homeRouter = Router()
    @State private var searchRouter = Router()
    @State private var favoritesRouter = Router()
    @State private var settingsRouter = Router()

    var body: some View {
        TabView {
            NavigationStack(path: $homeRouter.path) {
                HomeView()
                    .navigationDestination(for: Route.self) { route in
                        destination(for: route)
                    }
            }
            .environment(homeRouter)
            .tabItem { Label("Home", systemImage: "film.stack") }

            NavigationStack(path: $searchRouter.path) {
                SearchView()
                    .navigationDestination(for: Route.self) { route in
                        destination(for: route)
                    }
            }
            .environment(searchRouter)
            .tabItem { Label("Search", systemImage: "magnifyingglass") }

            NavigationStack(path: $favoritesRouter.path) {
                FavoritesView()
                    .navigationDestination(for: Route.self) { route in
                        destination(for: route)
                    }
            }
            .environment(favoritesRouter)
            .tabItem { Label("Favorites", systemImage: "heart") }

            NavigationStack(path: $settingsRouter.path) {
                SettingsView()
                    .navigationDestination(for: Route.self) { route in
                        destination(for: route)
                    }
            }
            .environment(settingsRouter)
            .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }

    /// Single source of truth for turning a `Route` into a screen. Centralizing
    /// it here means every tab pushes the same destinations.
    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .movieDetails(let id):
            // Placeholder until the Details screen is implemented in Phase 3.
            EmptyStateView(
                icon: "film",
                title: "Movie #\(id)",
                message: "Movie details arrive in a later phase."
            )
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    RootView()
        .environment(AppEnvironment())
}
