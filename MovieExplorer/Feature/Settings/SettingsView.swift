//
//  SettingsView.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import SwiftUI

/// Settings tab (placeholder).
///
/// The appearance picker (driving `preferredColorScheme`), content-language
/// picker and About section — all backed by a `SettingsStore` — are implemented
/// in Phase 4.
struct SettingsView: View {
    var body: some View {
        EmptyStateView(
            icon: "gearshape",
            title: "Settings",
            message: "Appearance and language options will live here."
        )
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack { SettingsView() }
}
