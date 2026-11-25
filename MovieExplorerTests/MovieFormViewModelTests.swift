//
//  MovieFormViewModelTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 25/11/2026.
//

import Testing
@testable import MovieExplorer

@MainActor
@Suite("MovieFormViewModel")
struct MovieFormViewModelTests {
    private func makeViewModel(_ mode: MovieFormViewModel.Mode, repo: FakeMovieRepository) -> MovieFormViewModel {
        MovieFormViewModel(
            mode: mode,
            getMovieDetails: GetMovieDetailsUseCase(repository: repo),
            createMovie: CreateMovieUseCase(repository: repo),
            updateMovie: UpdateMovieUseCase(repository: repo)
        )
    }

    private func fill(_ viewModel: MovieFormViewModel) {
        viewModel.form = MovieForm(title: "Arrival", overview: "Linguistics.", rating: "8", releaseYear: "2016")
    }

    @Test("add: a valid form is created on the server")
    func addCreates() async {
        let repo = FakeMovieRepository()
        let viewModel = makeViewModel(.add, repo: repo)
        fill(viewModel)

        await viewModel.save()

        #expect(repo.createdDrafts.map(\.title) == ["Arrival"])
        #expect(viewModel.savedMovie?.title == "Arrival")
        #expect(viewModel.errorMessage == nil)
    }

    @Test("an invalid form shows field errors and sends nothing")
    func invalidSendsNothing() async {
        let repo = FakeMovieRepository()
        let viewModel = makeViewModel(.add, repo: repo)

        await viewModel.save()

        #expect(repo.createdDrafts.isEmpty)
        #expect(viewModel.fieldErrors[.title] == "Title is required.")
    }

    @Test("a server error (409) is shown and the form stays")
    func serverError() async {
        let repo = FakeMovieRepository()
        repo.writeError = AppError.server(message: "A movie titled 'Arrival' from 2016 already exists (id 4).", statusCode: 409)
        let viewModel = makeViewModel(.add, repo: repo)
        fill(viewModel)

        await viewModel.save()

        #expect(viewModel.errorMessage == "A movie titled 'Arrival' from 2016 already exists (id 4).")
        #expect(viewModel.savedMovie == nil)
        #expect(viewModel.form.title == "Arrival")
    }

    @Test("edit: the form is filled from the server, then PATCHed")
    func editLoadsThenUpdates() async {
        let repo = FakeMovieRepository()
        repo.detailsResult = .success(.fixture(id: 7, title: "Old Title", rating: 8.0, releaseYear: "2020", genres: ["Drama", "War"]))
        let viewModel = makeViewModel(.edit(movieID: 7), repo: repo)

        await viewModel.load()
        #expect(viewModel.form.title == "Old Title")
        #expect(viewModel.form.rating == "8") // not "8.0"
        #expect(viewModel.form.genres == "Drama, War")

        viewModel.form.title = "New Title"
        await viewModel.save()

        #expect(repo.updatedDrafts.map(\.id) == [7])
        #expect(repo.updatedDrafts.first?.draft.title == "New Title")
    }

    @Test("editing a field clears its error")
    func editingClearsError() async {
        let viewModel = makeViewModel(.add, repo: FakeMovieRepository())
        await viewModel.save()
        #expect(viewModel.fieldErrors[.title] != nil)

        viewModel.fieldEdited(.title)

        #expect(viewModel.fieldErrors[.title] == nil)
    }
}
