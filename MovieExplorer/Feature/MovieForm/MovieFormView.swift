//
//  MovieFormView.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import SwiftUI

/// The Add / Edit movie sheet. `onSaved` receives the server's copy of the movie.
struct MovieFormView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: MovieFormViewModel?

    let mode: MovieFormViewModel.Mode
    var onSaved: (Movie) -> Void = { _ in }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(viewModel?.title ?? "")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbar }
        }
        .task {
            guard viewModel == nil else { return }
            let viewModel = environment.makeMovieFormViewModel(mode: mode)
            self.viewModel = viewModel
            await viewModel.load()
        }
        .onChange(of: viewModel?.savedMovie) { _, movie in
            guard let movie else { return }
            onSaved(movie)
            dismiss()
        }
        // No accidental swipe-down while saving.
        .interactiveDismissDisabled(viewModel?.isSaving == true)
    }

    @ViewBuilder
    private var content: some View {
        if let viewModel {
            if viewModel.isLoading {
                LoadingView(message: "Loading movie…")
            } else if let message = viewModel.loadErrorMessage {
                ErrorView(message: message) { Task { await viewModel.load() } }
            } else {
                form(viewModel)
            }
        } else {
            LoadingView()
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") { dismiss() }
                .disabled(viewModel?.isSaving == true)
        }
        ToolbarItem(placement: .confirmationAction) {
            if viewModel?.isSaving == true {
                ProgressView()
            } else {
                Button("Save") { Task { await viewModel?.save() } }
                    .disabled(viewModel == nil || viewModel?.isLoading == true || viewModel?.loadErrorMessage != nil)
                    .accessibilityIdentifier("movieForm.save")
            }
        }
    }

    private func form(_ viewModel: MovieFormViewModel) -> some View {
        @Bindable var viewModel = viewModel
        return Form {
            if let message = viewModel.errorMessage {
                Section {
                    Label(message, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("movieForm.serverError")
                }
            }
            Section("Movie") {
                field("Title", .title, text: $viewModel.form.title, viewModel: viewModel)
                field("Rating (0–10)", .rating, text: $viewModel.form.rating, viewModel: viewModel, keyboard: .decimalPad)
                field("Release year", .releaseYear, text: $viewModel.form.releaseYear, viewModel: viewModel, keyboard: .numberPad)
                field("Genres, separated by commas", .genres, text: $viewModel.form.genres, viewModel: viewModel)
            }
            Section("Overview") {
                TextField("What is it about?", text: $viewModel.form.overview, axis: .vertical)
                    .lineLimit(3...8)
                    .accessibilityIdentifier("movieForm.overview")
                    .onChange(of: viewModel.form.overview) { viewModel.fieldEdited(.overview) }
                errorText(viewModel.fieldErrors[.overview])
            }
            Section {
                field("Poster URL", .posterURL, text: $viewModel.form.posterURL, viewModel: viewModel, keyboard: .URL)
                field("Backdrop URL", .backdropURL, text: $viewModel.form.backdropURL, viewModel: viewModel, keyboard: .URL)
            } header: {
                Text("Images")
            } footer: {
                Text("Optional. Leave empty to use a placeholder picture.")
            }
        }
        .disabled(viewModel.isSaving)
    }

    private func field(
        _ title: String,
        _ field: MovieFormField,
        text: Binding<String>,
        viewModel: MovieFormViewModel,
        keyboard: UIKeyboardType = .default
    ) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xSmall) {
            TextField(title, text: text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .URL ? .never : .sentences)
                .autocorrectionDisabled(keyboard == .URL)
                .accessibilityIdentifier("movieForm.\(field)")
                .onChange(of: text.wrappedValue) { viewModel.fieldEdited(field) }
            errorText(viewModel.fieldErrors[field])
        }
    }

    @ViewBuilder
    private func errorText(_ message: String?) -> some View {
        if let message {
            Text(message)
                .font(.caption)
                .foregroundStyle(.red)
        }
    }
}
