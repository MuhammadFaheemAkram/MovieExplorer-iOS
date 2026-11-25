//
//  APIConfiguration.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

/// Where the Movie Explorer API lives (the FastAPI project in
/// `~/BitFuse/Python/movie-explorer-api`, port 8000).
///
/// The iOS Simulator shares the Mac's network, so `127.0.0.1` IS the Mac.
/// (The Android emulator needs the special `10.0.2.2` instead.)
///
/// To point the app somewhere else (a phone on the same Wi-Fi, a staging
/// server), set `MOVIE_API_BASE_URL` in the scheme's environment variables,
/// e.g. `http://192.168.1.20:8000/api/v1/`. No code change needed.
enum APIConfiguration {
    static let defaultBaseURL = URL(string: "http://127.0.0.1:8000/api/v1/")!

    static var baseURL: URL {
        if let override = ProcessInfo.processInfo.environment["MOVIE_API_BASE_URL"],
           let url = URL(string: override) {
            return url
        }
        return defaultBaseURL
    }
}
