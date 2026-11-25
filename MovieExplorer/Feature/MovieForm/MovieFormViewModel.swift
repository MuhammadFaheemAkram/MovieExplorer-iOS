//
//  MovieFormViewModel.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation
import Observation

/// One view model for both "Add movie" and "Edit movie" (as on Android).
///
/// The text fields bind straight to `form` (an `@Observable` property), so
/// every keystroke lands synchronously: no lost characters while typing.
@MainActor
@Observable
final class MovieFormViewModel {
    enum Mode: Equatable, Sendable {
        case add
        case edit(movieID: Int)
    }

    let mode: Mode
    var form = MovieForm()
    /// Shown only after "Save"; editing a field clears its own error.
    private(set) var fieldErrors: [MovieFormField: String] = [:]
    /// Edit mode: the movie is being loaded into the form.
    private(set) var isLoading = false
    private(set) var loadErrorMessage: String?
    private(set) var isSaving = false
    /// From the server, e.g. a duplicate title + year (409) or no connection.
    private(set) var errorMessage: String?
    /// Set once the server saved the movie; the view closes the sheet.
    private(set) var savedMovie: Movie?

    private let getMovieDetails: GetMovieDetailsUseCase
    private let createMovie: CreateMovieUseCase
    private let updateMovie: UpdateMovieUseCase

    init(
        mode: Mode,
        getMovieDetails: GetMovieDetailsUseCase,
        createMovie: CreateMovieUseCase,
        updateMovie: UpdateMovieUseCase
    ) {
        self.mode = mode
        self.getMovieDetails = getMovieDetails
        self.createMovie = createMovie
        self.updateMovie = updateMovie
    }

    var isEditing: Bool { mode != .add }
    var title: String { isEditing ? "Edit Movie" : "Add Movie" }

    /// Edit mode: fetch the CURRENT values from the server (not a possibly
    /// stale copy from the previous screen) and pre-fill the form.
    func load() async {
        guard case .edit(let movieID) = mode else { return }
        isLoading = true
        loadErrorMessage = nil
        do {
            let movie = try await getMovieDetails(id: movieID)
            form = MovieForm(
                title: movie.title,
                overview: movie.overview,
                rating: Self.ratingText(movie.rating),
                releaseYear: movie.releaseYear,
                genres: movie.genres.joined(separator: ", "),
                posterURL: movie.posterURL?.absoluteString ?? "",
                backdropURL: movie.backdropURL?.absoluteString ?? ""
            )
        } catch {
            loadErrorMessage = Self.message(for: error)
        }
        isLoading = false
    }

    /// Called by the view when a field changes, to clear that field's error.
    func fieldEdited(_ field: MovieFormField) {
        fieldErrors[field] = nil
        errorMessage = nil
    }

    func save() async {
        guard !isSaving, !isLoading else { return }
        let draft: MovieDraft
        switch MovieFormValidator.validate(form) {
        case .invalid(let errors):
            fieldErrors = errors
            return
        case .valid(let valid):
            draft = valid
        }

        isSaving = true
        fieldErrors = [:]
        errorMessage = nil
        do {
            switch mode {
            case .add:
                savedMovie = try await createMovie(draft)            // POST
            case .edit(let movieID):
                savedMovie = try await updateMovie(id: movieID, draft) // PATCH
            }
        } catch {
            errorMessage = Self.message(for: error)
        }
        isSaving = false
    }

    /// 8.0 -> "8", 8.25 -> "8.25" (not "8.0" in the text field).
    private static func ratingText(_ rating: Double) -> String {
        rating.rounded() == rating ? String(Int(rating)) : String(rating)
    }

    private static func message(for error: Error) -> String {
        (error as? AppError)?.errorDescription ?? "Something went wrong. Please try again."
    }
}
