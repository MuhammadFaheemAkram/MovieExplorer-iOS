//
//  FavoritesStoreTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 15/07/2026.
//

import Testing
import Foundation
@testable import MovieExplorer

/// Exercises the SwiftData-backed store against a fresh in-memory container per
/// test, so there's no shared state and nothing touches disk.
@Suite("FavoritesStore")
struct FavoritesStoreTests {

    private func makeStore() -> FavoritesStore {
        FavoritesStore(modelContainer: PersistenceController.makeContainer(inMemory: true))
    }

    @Test("toggle inserts a favorite, then removes it")
    func insertAndRemove() async throws {
        let store = makeStore()
        #expect(await store.isFavorite(id: 1) == false)

        try await store.toggle(.fixture(id: 1, title: "One"))
        #expect(await store.isFavorite(id: 1) == true)
        let afterAdd = await store.favorites()
        #expect(afterAdd.map(\.id) == [1])
        #expect(afterAdd.first?.isFavorite == true)

        try await store.toggle(.fixture(id: 1, title: "One"))
        #expect(await store.isFavorite(id: 1) == false)
        #expect(await store.favorites().isEmpty)
    }

    @Test("favorites are returned newest-first")
    func newestFirstOrdering() async throws {
        let store = makeStore()
        try await store.toggle(.fixture(id: 1, title: "First"))
        try await Task.sleep(for: .milliseconds(10)) // guarantee distinct timestamps
        try await store.toggle(.fixture(id: 2, title: "Second"))

        let favorites = await store.favorites()

        #expect(favorites.map(\.id) == [2, 1])
    }

    @Test("observe emits the current snapshot and every change")
    func observeEmitsUpdates() async throws {
        let store = makeStore()
        var iterator = (await store.observe()).makeAsyncIterator()

        let initial = await iterator.next()
        #expect(initial == [])

        try await store.toggle(.fixture(id: 7, title: "Seven"))
        let afterAdd = await iterator.next()
        #expect(afterAdd?.map(\.id) == [7])

        try await store.toggle(.fixture(id: 7, title: "Seven"))
        let afterRemove = await iterator.next()
        #expect(afterRemove == [])
    }
}
