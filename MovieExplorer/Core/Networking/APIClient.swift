//
//  APIClient.swift
//  MovieExplorer
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation

/// A small `URLSession` wrapper for a JSON REST API.
///
/// It does three jobs, so the services above it stay one line per endpoint:
/// 1. builds the request (base URL + path + query, JSON body, headers);
/// 2. checks the HTTP status;
/// 3. turns EVERY failure into an `AppError` the UI can show:
///
///    | What happened                  | AppError                                  |
///    |--------------------------------|-------------------------------------------|
///    | no connection / server down    | `.network`                                |
///    | 4xx / 5xx                      | `.server(message:statusCode:)` with the   |
///    |                                | API's own `"detail"` text                 |
///    | the JSON didn't match the DTO  | `.decoding`                               |
///
/// The same idea as the Android app's `safeApiCall { }`.
/// It's a `struct` of `Sendable` values, so it can be used from any task.
struct APIClient: Sendable {
    let baseURL: URL
    let session: URLSession

    init(baseURL: URL = APIConfiguration.baseURL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    // MARK: - Requests

    /// GET and decode the JSON body into `Response`.
    func get<Response: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> Response {
        let data = try await perform(makeRequest(method: "GET", path: path, query: query))
        return try decode(Response.self, from: data)
    }

    /// POST / PATCH with a JSON body, decoding the JSON answer.
    func send<Body: Encodable & Sendable, Response: Decodable>(
        _ method: String,
        _ path: String,
        body: Body
    ) async throws -> Response {
        var request = makeRequest(method: method, path: path)
        request.httpBody = try JSONEncoder().encode(body)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let data = try await perform(request)
        return try decode(Response.self, from: data)
    }

    /// PUT / POST WITHOUT a body (e.g. `PUT /favorites/3`), decoding the JSON answer.
    func send<Response: Decodable>(_ method: String, _ path: String) async throws -> Response {
        let data = try await perform(makeRequest(method: method, path: path))
        return try decode(Response.self, from: data)
    }

    /// For endpoints that answer **204 No Content** (DELETE): nothing to decode.
    func sendWithoutResponse(_ method: String, _ path: String) async throws {
        _ = try await perform(makeRequest(method: method, path: path))
    }

    // MARK: - Internals

    private func makeRequest(method: String, path: String, query: [URLQueryItem] = []) -> URLRequest {
        // appending(path:) keeps the base path: ".../api/v1/" + "movies/3"
        var components = URLComponents(url: baseURL.appending(path: path), resolvingAgainstBaseURL: false)!
        if !query.isEmpty { components.queryItems = query }
        var request = URLRequest(url: components.url!)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 15
        return request
    }

    private func perform(_ request: URLRequest) async throws -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where error.code == .cancelled {
            // The screen went away and cancelled its task: not a failure to show.
            throw CancellationError()
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            // Server not running, wrong address, no Wi-Fi, timeout...
            throw AppError.network
        }

        guard let http = response as? HTTPURLResponse else { throw AppError.unknown }
        guard (200..<300).contains(http.statusCode) else {
            throw AppError.server(message: Self.readableMessage(from: data, statusCode: http.statusCode),
                                  statusCode: http.statusCode)
        }
        return data
    }

    private func decode<Response: Decodable>(_ type: Response.Type, from data: Data) throws -> Response {
        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            throw AppError.decoding
        }
    }

    /// The API's error body is always `{"detail": ...}`:
    /// - 404 / 409: a sentence -> used as is ("Movie with id 5 was not found.")
    /// - 422: a LIST of field errors -> the first one, as "rating: Input should be ..."
    static func readableMessage(from data: Data, statusCode: Int) -> String {
        let fallback = "Server error (HTTP \(statusCode)). Please try again."
        guard let error = try? JSONDecoder().decode(APIErrorDTO.self, from: data) else { return fallback }
        switch error.detail {
        case .message(let text):
            return text
        case .fieldErrors(let fieldErrors):
            guard let first = fieldErrors.first else { return fallback }
            guard let field = first.field else { return first.msg }
            return "\(field): \(first.msg)"
        case .none:
            return fallback
        }
    }
}
