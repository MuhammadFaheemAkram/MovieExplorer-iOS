//
//  MovieFormValidatorTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 25/11/2026.
//

import Testing
@testable import MovieExplorer

/// The same rules as the API's `MovieCreate` (and the Android validator).
@Suite("MovieFormValidator")
struct MovieFormValidatorTests {
    private let valid = MovieForm(title: "  Dune  ", overview: "Spice.", rating: "8,5", releaseYear: "2021", genres: "Sci-Fi")

    @Test("a valid form becomes a trimmed draft with placeholder images")
    func validForm() throws {
        guard case .valid(let draft) = MovieFormValidator.validate(valid) else {
            Issue.record("Expected valid")
            return
        }
        #expect(draft.title == "Dune")
        #expect(draft.rating == 8.5) // "8,5" accepted
        #expect(draft.releaseYear == 2021)
        #expect(draft.posterURL == "https://picsum.photos/seed/dune/500/750")
        #expect(draft.backdropURL == "https://picsum.photos/seed/dune-backdrop/1200/675")
    }

    @Test("an empty form reports every required field")
    func emptyForm() {
        guard case .invalid(let errors) = MovieFormValidator.validate(MovieForm()) else {
            Issue.record("Expected invalid")
            return
        }
        #expect(Set(errors.keys) == [.title, .overview, .rating, .releaseYear])
    }

    @Test("rating and year limits match the API", arguments: [
        ("10.1", "2021", MovieFormField.rating),
        ("-1", "2021", MovieFormField.rating),
        ("7", "1887", MovieFormField.releaseYear),
        ("7", "2101", MovieFormField.releaseYear),
    ])
    func limits(rating: String, year: String, field: MovieFormField) {
        var form = valid
        form.rating = rating
        form.releaseYear = year
        guard case .invalid(let errors) = MovieFormValidator.validate(form) else {
            Issue.record("Expected invalid")
            return
        }
        #expect(errors.keys.contains(field))
    }

    @Test("an image link must start with http(s)")
    func badURL() {
        var form = valid
        form.posterURL = "ftp://example.com/a.png"
        guard case .invalid(let errors) = MovieFormValidator.validate(form) else {
            Issue.record("Expected invalid")
            return
        }
        #expect(errors[.posterURL] == "Start the link with http:// or https://")
    }

    @Test("genres: trimmed, no blanks, no duplicates ignoring case")
    func genres() {
        #expect(MovieFormValidator.parseGenres("  sci-fi, Drama,, DRAMA ") == ["sci-fi", "Drama"])
    }

    @Test("more than 10 genres is rejected")
    func tooManyGenres() {
        var form = valid
        form.genres = (1...11).map { "G\($0)" }.joined(separator: ",")
        guard case .invalid(let errors) = MovieFormValidator.validate(form) else {
            Issue.record("Expected invalid")
            return
        }
        #expect(errors[.genres] == "Use at most 10 genres.")
    }
}
