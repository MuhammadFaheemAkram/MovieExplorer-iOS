//
//  MovieDraft.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

/// The editable fields of a movie, as entered in the Add / Edit form.
///
/// No `id` (the server assigns it on create) and no favorite state. Built
/// only by `MovieFormValidator`, so a draft is always valid.
struct MovieDraft: Sendable, Equatable {
    let title: String
    let overview: String
    let posterURL: String
    let backdropURL: String
    let rating: Double
    let releaseYear: Int
    let genres: [String]
}
