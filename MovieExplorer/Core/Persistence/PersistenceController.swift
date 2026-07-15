//
//  PersistenceController.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
import SwiftData

/// Factory for the app's SwiftData `ModelContainer`.
///
/// Centralizing container creation keeps the schema in one place and gives tests
/// an easy in-memory container (no disk writes, isolated per test).
enum PersistenceController {
    static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let schema = Schema([FavoriteMovie.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}
