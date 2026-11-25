//
//  MovieFormValidator.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

enum MovieFormField: Hashable, Sendable, CaseIterable {
    case title, overview, rating, releaseYear, genres, posterURL, backdropURL
}

/// Raw text exactly as typed: everything is a String until validation succeeds.
struct MovieForm: Equatable, Sendable {
    var title = ""
    var overview = ""
    var rating = ""
    var releaseYear = ""
    var genres = ""
    var posterURL = ""
    var backdropURL = ""
}

enum MovieFormValidationResult: Equatable, Sendable {
    case valid(MovieDraft)
    case invalid([MovieFormField: String])
}

/// Mirrors the API's rules (`MovieCreate` in movie-explorer-api) so the user
/// gets instant, per-field feedback instead of a round trip. The server still
/// checks everything again: this is a convenience, not the source of truth.
/// A port of the Android app's `MovieFormValidator`, same rules and messages.
enum MovieFormValidator {
    static let titleMaxLength = 200
    static let overviewMaxLength = 5_000
    static let urlMaxLength = 500
    static let genreMaxLength = 50
    static let maxGenres = 10
    static let ratingRange = 0.0...10.0
    static let yearRange = 1888...2100 // 1888: the first film ever recorded

    static func validate(_ form: MovieForm) -> MovieFormValidationResult {
        var errors: [MovieFormField: String] = [:]

        let title = form.title.trimmingCharacters(in: .whitespacesAndNewlines)
        if title.isEmpty {
            errors[.title] = "Title is required."
        } else if title.count > titleMaxLength {
            errors[.title] = "Use at most \(titleMaxLength) characters."
        }

        let overview = form.overview.trimmingCharacters(in: .whitespacesAndNewlines)
        if overview.isEmpty {
            errors[.overview] = "Overview is required."
        } else if overview.count > overviewMaxLength {
            errors[.overview] = "Use at most \(overviewMaxLength) characters."
        }

        // Accept "7,5" too: some keyboards and regions use a comma as the decimal separator.
        let rating = Double(form.rating.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
        if rating == nil || !ratingRange.contains(rating!) {
            errors[.rating] = "Enter a number from 0 to 10."
        }

        let releaseYear = Int(form.releaseYear.trimmingCharacters(in: .whitespaces))
        if releaseYear == nil || !yearRange.contains(releaseYear!) {
            errors[.releaseYear] = "Enter a year from \(yearRange.lowerBound) to \(yearRange.upperBound)."
        }

        let genres = parseGenres(form.genres)
        if genres.count > maxGenres {
            errors[.genres] = "Use at most \(maxGenres) genres."
        } else if genres.contains(where: { $0.count > genreMaxLength }) {
            errors[.genres] = "Each genre can have at most \(genreMaxLength) characters."
        }

        let posterURL = form.posterURL.trimmingCharacters(in: .whitespaces)
        if let message = urlError(posterURL) { errors[.posterURL] = message }
        let backdropURL = form.backdropURL.trimmingCharacters(in: .whitespaces)
        if let message = urlError(backdropURL) { errors[.backdropURL] = message }

        guard errors.isEmpty, let rating, let releaseYear else { return .invalid(errors) }

        let seed = imageSeed(for: title)
        return .valid(
            MovieDraft(
                title: title,
                overview: overview,
                // Empty = no picture of their own: a placeholder (same seed = same picture).
                posterURL: posterURL.isEmpty ? "https://picsum.photos/seed/\(seed)/500/750" : posterURL,
                backdropURL: backdropURL.isEmpty ? "https://picsum.photos/seed/\(seed)-backdrop/1200/675" : backdropURL,
                rating: rating,
                releaseYear: releaseYear,
                genres: genres
            )
        )
    }

    /// "  sci-fi, Drama,, DRAMA " -> ["sci-fi", "Drama"]: trimmed, no blanks,
    /// no duplicates ignoring case (the API does the same).
    static func parseGenres(_ text: String) -> [String] {
        var genres: [String] = []
        for raw in text.split(separator: ",") {
            let genre = raw.trimmingCharacters(in: .whitespaces)
            let isDuplicate = genres.contains { $0.caseInsensitiveCompare(genre) == .orderedSame }
            if !genre.isEmpty && !isDuplicate {
                genres.append(genre)
            }
        }
        return genres
    }

    /// Empty is allowed (a placeholder is used instead).
    private static func urlError(_ url: String) -> String? {
        if url.isEmpty { return nil }
        if url.count > urlMaxLength { return "Use at most \(urlMaxLength) characters." }
        if !url.hasPrefix("http://") && !url.hasPrefix("https://") {
            return "Start the link with http:// or https://"
        }
        return nil
    }

    /// "The Last Lantern" -> "the-last-lantern".
    private static func imageSeed(for title: String) -> String {
        let slug = title.lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return slug.isEmpty ? "movie-\(abs(title.hashValue))" : slug
    }
}
