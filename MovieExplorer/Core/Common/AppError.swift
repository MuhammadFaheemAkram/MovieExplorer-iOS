//
//  AppError.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// App-wide error vocabulary.
///
/// A single, shared error type lets every layer (service → repository → view
/// model) speak the same language, so the UI only ever has to render a small,
/// stable set of failure states. It is `Sendable` so it can cross actor
/// boundaries (e.g. thrown from a background service to a `@MainActor` view model).
enum AppError: LocalizedError, Equatable, Sendable {
    case network
    case decoding
    case notFound
    case unknown

    /// User-facing copy. Kept here so error messaging stays consistent app-wide.
    var errorDescription: String? {
        switch self {
        case .network:
            "Something went wrong while loading. Check your connection and try again."
        case .decoding:
            "We couldn't read the data. Please try again."
        case .notFound:
            "We couldn't find what you were looking for."
        case .unknown:
            "An unexpected error occurred. Please try again."
        }
    }
}
