//
//  SettingsStoreTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 15/07/2026.
//

import Testing
import Foundation
@testable import MovieExplorer

/// Uses a unique `UserDefaults` suite per test (cleaned up afterwards) so there's
/// no shared state and the device defaults are untouched.
@Suite("SettingsStore")
struct SettingsStoreTests {

    private func makeStore() -> (store: SettingsStore, suite: String) {
        let suite = "test.settings.\(UUID().uuidString)"
        return (SettingsStore(suiteName: suite), suite)
    }

    private func cleanUp(_ suite: String) {
        UserDefaults(suiteName: suite)?.removePersistentDomain(forName: suite)
    }

    @Test("defaults to system appearance and English")
    func defaults() async {
        let (store, suite) = makeStore()
        defer { cleanUp(suite) }

        var iterator = (await store.observe()).makeAsyncIterator()
        let initial = await iterator.next()

        #expect(initial == AppSettings(theme: .system, language: .en))
    }

    @Test("persists and emits theme and language changes")
    func persistsAndEmits() async {
        let (store, suite) = makeStore()
        defer { cleanUp(suite) }

        var iterator = (await store.observe()).makeAsyncIterator()
        _ = await iterator.next() // initial snapshot

        await store.updateTheme(.dark)
        let afterTheme = await iterator.next()
        #expect(afterTheme?.theme == .dark)

        await store.updateLanguage(.ar)
        let afterLanguage = await iterator.next()
        #expect(afterLanguage?.language == .ar)
        #expect(afterLanguage?.theme == .dark) // earlier change stuck
    }

    @Test("a new store reads previously persisted values")
    func persistsAcrossInstances() async {
        let (store, suite) = makeStore()
        defer { cleanUp(suite) }

        await store.updateTheme(.light)

        let reopened = SettingsStore(suiteName: suite)
        var iterator = (await reopened.observe()).makeAsyncIterator()
        let restored = await iterator.next()

        #expect(restored?.theme == .light)
    }
}
