//
//  SettingsStore.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// `UserDefaults`-backed settings store.
///
/// This is the concrete persistence for preferences that `@AppStorage` would
/// otherwise scatter across views. Wrapping `UserDefaults` in one type keeps the
/// keys in a single place and lets the rest of the app depend on a protocol.
/// Modelled as an `actor` so its observer continuations are managed safely; it
/// yields the current `AppSettings` on subscribe and again after each change.
actor SettingsStore {
    private let defaults: UserDefaults
    private var continuations: [UUID: AsyncStream<AppSettings>.Continuation] = [:]

    init(suiteName: String? = nil) {
        self.defaults = suiteName.flatMap { UserDefaults(suiteName: $0) } ?? .standard
    }

    func observe() -> AsyncStream<AppSettings> {
        AsyncStream { continuation in
            let id = UUID()
            continuations[id] = continuation
            continuation.onTermination = { [weak self] _ in
                Task { await self?.removeContinuation(id) }
            }
            continuation.yield(current())
        }
    }

    func updateTheme(_ theme: AppTheme) {
        defaults.set(theme.rawValue, forKey: Keys.theme)
        notifyObservers()
    }

    func updateLanguage(_ language: ContentLanguage) {
        defaults.set(language.rawValue, forKey: Keys.language)
        notifyObservers()
    }

    func updateMovieManagement(_ enabled: Bool) {
        defaults.set(enabled, forKey: Keys.movieManagement)
        notifyObservers()
    }

    private func current() -> AppSettings {
        let theme = defaults.string(forKey: Keys.theme).flatMap(AppTheme.init(rawValue:)) ?? .system
        let language = defaults.string(forKey: Keys.language).flatMap(ContentLanguage.init(rawValue:)) ?? .en
        // bool(forKey:) is false when the key was never set: off by default.
        let movieManagement = defaults.bool(forKey: Keys.movieManagement)
        return AppSettings(theme: theme, language: language, movieManagementEnabled: movieManagement)
    }

    private func notifyObservers() {
        let snapshot = current()
        for continuation in continuations.values {
            continuation.yield(snapshot)
        }
    }

    private func removeContinuation(_ id: UUID) {
        continuations[id] = nil
    }

    private enum Keys {
        static let theme = "settings.theme"
        static let language = "settings.language"
        static let movieManagement = "settings.movieManagement"
    }
}
