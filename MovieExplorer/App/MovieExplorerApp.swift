//
//  MovieExplorerApp.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// App entry point.
///
/// The composition root (`AppEnvironment`) is created once here and shared with
/// the whole view tree via the environment. (`ModelContainer` for SwiftData is
/// wired in from Phase 3 onwards.)
@main
struct MovieExplorerApp: App {
    @State private var appEnvironment = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appEnvironment)
        }
    }
}
