//
//  ContentLanguage.swift
//  MovieExplorer
//
//  Created by BitFuse on 15/07/2026.
//

import Foundation

/// User-selectable content language. This project persists the selection and
/// surfaces it as a label; it deliberately does not wire up full localization.
enum ContentLanguage: String, CaseIterable, Sendable, Identifiable {
    case en
    case es
    case de
    case ar

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .en: "English"
        case .es: "Español"
        case .de: "Deutsch"
        case .ar: "العربية"
        }
    }
}
