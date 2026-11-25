//
//  SettingsRepositoryImpl.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// Default `SettingsRepository`, backed by the `UserDefaults` `SettingsStore`.
/// Forwards the store actor's async stream through a synchronously-returned stream
/// (the same bridging pattern used for favorites).
final class SettingsRepositoryImpl: SettingsRepository {
    private let store: SettingsStore

    init(store: SettingsStore) {
        self.store = store
    }

    func observeSettings() -> AsyncStream<AppSettings> {
        AsyncStream { continuation in
            let task = Task {
                for await settings in await store.observe() {
                    continuation.yield(settings)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    func updateTheme(_ theme: AppTheme) async {
        await store.updateTheme(theme)
    }

    func updateLanguage(_ language: ContentLanguage) async {
        await store.updateLanguage(language)
    }

    func updateMovieManagement(_ enabled: Bool) async {
        await store.updateMovieManagement(enabled)
    }
}
