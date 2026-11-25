//
//  SearchViewModel.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation
import Observation
import Combine

/// Search screen view model with a **debounced** query.
///
/// Query changes are pushed into a Combine `PassthroughSubject`; `debounce` waits
/// for a 300 ms pause before searching, and `removeDuplicates` avoids repeat
/// requests. This is the one place the project uses Combine — for a continuous
/// reactive stream — while the actual search stays `async/await`. The debounce
/// interval is injectable so tests can run fast.
@MainActor
@Observable
final class SearchViewModel {
    private(set) var query: String = ""
    private(set) var state: SearchState = .idle

    private let searchMovies: SearchMoviesUseCase
    private let observeCatalogChanges: ObserveCatalogChangesUseCase?
    private let subject = PassthroughSubject<String, Never>()
    private var cancellable: AnyCancellable?

    init(
        searchMovies: SearchMoviesUseCase,
        observeCatalogChanges: ObserveCatalogChangesUseCase? = nil,
        debounceMilliseconds: Int = 300
    ) {
        self.searchMovies = searchMovies
        self.observeCatalogChanges = observeCatalogChanges
        cancellable = subject
            .debounce(for: .milliseconds(debounceMilliseconds), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] query in
                Task { await self?.runSearch(query) }
            }
    }

    /// Called by the `.searchable` binding on every keystroke.
    func queryChanged(_ text: String) {
        query = text
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { state = .idle }
        subject.send(trimmed)
    }

    /// API integration: a movie was added, edited or deleted: run the current
    /// search again so the results aren't stale (an edited title may now match).
    func observeCatalogChangesAndSearchAgain() async {
        guard let observeCatalogChanges else { return }
        for await _ in observeCatalogChanges() {
            let current = query.trimmingCharacters(in: .whitespacesAndNewlines)
            if !current.isEmpty { await runSearch(current) }
        }
    }

    private func runSearch(_ query: String) async {
        guard !query.isEmpty else {
            state = .idle
            return
        }
        state = .loading
        do {
            let results = try await searchMovies(query: query)
            state = results.isEmpty ? .noResults : .results(results)
        } catch {
            state = .error(Self.message(for: error))
        }
    }

    private static func message(for error: Error) -> String {
        (error as? AppError)?.errorDescription ?? "Something went wrong. Please try again."
    }
}
