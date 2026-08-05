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
/// resolves to the Details screen. The whole `TabView`'s color scheme follows the
/// user's appearance setting, observed from the settings store for the app's life.
struct RootView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var homeRouter = Router()
    @State private var searchRouter = Router()
    @State private var favoritesRouter = Router()
    @State private var settingsRouter = Router()
    @State private var colorScheme: ColorScheme?

    var body: some View {
        TabView {
            NavigationStack(path: $homeRouter.path) {
                HomeView()
                    .navigationDestination(for: Route.self) { destination(for: $0) }
            }
            .environment(homeRouter)
            .tabItem { Label("Home", systemImage: "film.stack") }

            NavigationStack(path: $searchRouter.path) {
                SearchView()
                    .navigationDestination(for: Route.self) { destination(for: $0) }
            }
            .environment(searchRouter)
            .tabItem { Label("Search", systemImage: "magnifyingglass") }

            NavigationStack(path: $favoritesRouter.path) {
                FavoritesView()
                    .navigationDestination(for: Route.self) { destination(for: $0) }
            }
            .environment(favoritesRouter)
            .tabItem { Label("Favorites", systemImage: "heart") }

            NavigationStack(path: $settingsRouter.path) {
                SettingsView()
                    .navigationDestination(for: Route.self) { destination(for: $0) }
            }
            .environment(settingsRouter)
            .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(Color.brand)
        .preferredColorScheme(colorScheme)
        .task {
            // RootView never disappears, so this observation lives for the app's
            // lifetime and keeps the appearance in sync with the setting.
            for await settings in environment.observeAppSettings() {
                colorScheme = settings.theme.colorScheme
            }
        }
    }

    /// Single source of truth for turning a `Route` into a screen.
    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .movieDetails(let id):
            MovieDetailsView(movieID: id)
        }
    }
}

#Preview {
    RootView()
        .environment(AppEnvironment())
}
