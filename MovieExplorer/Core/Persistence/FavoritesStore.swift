//
//  FavoritesStore.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
import SwiftData

/// The single source of truth for favorites, backed by SwiftData.
///
/// `@ModelActor` gives the store its own `ModelContext` on a dedicated executor,
/// so all favorite reads/writes are serialized off the main actor. Every mutation
/// goes through `toggle`, which re-queries and pushes a fresh snapshot to all
/// `observe()` subscribers — that's how the UI stays live and consistent without
/// any view touching SwiftData directly. It maps `@Model` → domain `Movie` before
/// yielding, because `FavoriteMovie` (context-bound, non-`Sendable`) must never
/// cross the actor boundary.
@ModelActor
actor FavoritesStore {
    private var continuations: [UUID: AsyncStream<[Movie]>.Continuation] = [:]

    /// Emits the current favorites immediately, then again after every change.
    func observe() -> AsyncStream<[Movie]> {
        AsyncStream { continuation in
            let id = UUID()
            continuations[id] = continuation
            continuation.onTermination = { [weak self] _ in
                Task { await self?.removeContinuation(id) }
            }
            continuation.yield(favorites())
        }
    }

    /// Current favorites, newest first. Also used by tests.
    func favorites() -> [Movie] {
        let descriptor = FetchDescriptor<FavoriteMovie>(
            sortBy: [SortDescriptor(\.dateAdded, order: .reverse)]
        )
        let models = (try? modelContext.fetch(descriptor)) ?? []
        return models.map { $0.toDomain() }
    }

    func isFavorite(id: Int) -> Bool {
        let target = id
        let descriptor = FetchDescriptor<FavoriteMovie>(predicate: #Predicate { $0.id == target })
        let count = (try? modelContext.fetchCount(descriptor)) ?? 0
        return count > 0
    }

    /// Adds the movie if absent, removes it if present, then notifies observers.
    func toggle(_ movie: Movie) throws {
        let target = movie.id
        let descriptor = FetchDescriptor<FavoriteMovie>(predicate: #Predicate { $0.id == target })
        if let existing = try modelContext.fetch(descriptor).first {
            modelContext.delete(existing)
        } else {
            modelContext.insert(movie.toFavoriteMovie(dateAdded: Date()))
        }
        try modelContext.save()
        notifyObservers()
    }

    private func removeContinuation(_ id: UUID) {
        continuations[id] = nil
    }

    private func notifyObservers() {
        let snapshot = favorites()
        for continuation in continuations.values {
            continuation.yield(snapshot)
        }
    }
}
