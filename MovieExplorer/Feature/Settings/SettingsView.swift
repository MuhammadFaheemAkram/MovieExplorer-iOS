//
//  SettingsView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Settings tab: appearance picker (drives the app's color scheme), content
/// language picker, and an About section. All choices persist via `SettingsStore`
/// and update the UI immediately.
struct SettingsView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var viewModel: SettingsViewModel?

    var body: some View {
        Form {
            if let viewModel {
                appearanceSection(viewModel)
                languageSection(viewModel)
                managementSection(viewModel)
                aboutSection
            }
        }
        .navigationTitle("Settings")
        .task {
            let viewModel = self.viewModel ?? environment.makeSettingsViewModel()
            if self.viewModel == nil { self.viewModel = viewModel }
            await viewModel.observe()
        }
    }

    private func appearanceSection(_ viewModel: SettingsViewModel) -> some View {
        Section("Appearance") {
            Picker(
                "Appearance",
                selection: Binding(
                    get: { viewModel.settings.theme },
                    set: { viewModel.selectTheme($0) }
                )
            ) {
                ForEach(AppTheme.allCases) { Text($0.displayName).tag($0) }
            }
            .pickerStyle(.segmented)
        }
    }

    private func languageSection(_ viewModel: SettingsViewModel) -> some View {
        Section("Content Language") {
            Picker(
                "Language",
                selection: Binding(
                    get: { viewModel.settings.language },
                    set: { viewModel.selectLanguage($0) }
                )
            ) {
                ForEach(ContentLanguage.allCases) { Text($0.displayName).tag($0) }
            }
        }
    }

    /// API integration: the same switch as the Android app's "Manage movies".
    private func managementSection(_ viewModel: SettingsViewModel) -> some View {
        Section {
            Toggle(
                "Manage movies",
                isOn: Binding(
                    get: { viewModel.settings.movieManagementEnabled },
                    set: { viewModel.setMovieManagementEnabled($0) }
                )
            )
            .accessibilityIdentifier("settings.manageMovies")
        } header: {
            Text("Movie Catalog")
        } footer: {
            Text("Shows Add, Edit and Delete. Changes go to the Movie Explorer server for everyone. The server has no login yet, so this only hides the buttons.")
        }
    }

    private var aboutSection: some View {
        Section("About") {
            LabeledContent("App", value: "MovieExplorer")
            LabeledContent("Version", value: Self.appVersion)
            LabeledContent("Server", value: APIConfiguration.baseURL.absoluteString)
            Text("A learning-focused, production-inspired iOS app built with SwiftUI, Swift 6, and a clean, layered architecture.")
                .font(.metadata)
                .foregroundStyle(Color.secondaryText)
        }
    }

    private static var appVersion: String {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }
}
