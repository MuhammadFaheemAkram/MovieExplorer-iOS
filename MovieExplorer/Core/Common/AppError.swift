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
    /// API integration: the server answered with an error (4xx / 5xx). The
    /// message is the API's own "detail" text, e.g. "A movie titled 'Dune'
    /// from 2021 already exists (id 4)." for a 409.
    case server(message: String, statusCode: Int)

    /// User-facing copy. Kept here so error messaging stays consistent app-wide.
    var errorDescription: String? {
        switch self {
        case .network:
            "Could not reach the Movie Explorer server. Make sure the backend is running and try again."
        case .decoding:
            "We couldn't read the data. Please try again."
        case .notFound:
            "We couldn't find what you were looking for."
        case .unknown:
            "An unexpected error occurred. Please try again."
        case .server(let message, _):
            message
        }
    }
}
