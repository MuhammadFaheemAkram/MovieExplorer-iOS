//
//  Broadcast.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

/// Holds one value and pushes every new value to all current observers.
///
/// A tiny Swift version of Kotlin's `MutableStateFlow`: each `stream()` gets
/// the current value at once (if there is one), then every change. An `actor`,
/// so many tasks can read and write it safely.
///
/// Used by the repository for the favorites list and the "catalog changed"
/// counter, the two things several screens need to react to.
actor Broadcast<Value: Sendable> {
    private(set) var value: Value?
    private var continuations: [UUID: AsyncStream<Value>.Continuation] = [:]

    /// `nil` = nothing known yet: observers wait for the first `send`.
    init(_ initialValue: Value? = nil) {
        self.value = initialValue
    }

    func stream() -> AsyncStream<Value> {
        AsyncStream { continuation in
            let id = UUID()
            continuations[id] = continuation
            continuation.onTermination = { [weak self] _ in
                Task { await self?.remove(id) }
            }
            if let value { continuation.yield(value) }
        }
    }

    func send(_ newValue: Value) {
        value = newValue
        for continuation in continuations.values {
            continuation.yield(newValue)
        }
    }

    /// Read-modify-write in one step (no other task can change it in between).
    func update(_ transform: (Value?) -> Value) {
        send(transform(value))
    }

    private func remove(_ id: UUID) {
        continuations[id] = nil
    }
}
