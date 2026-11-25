//
//  APIClientTests.swift
//  MovieExplorerTests
//
//  Created by BitFuse on 25/11/2026.
//

import Foundation
import Testing
@testable import MovieExplorer

/// Answers every request of the test URLSession with a canned response, and
/// records the request. No real network.
final class StubURLProtocol: URLProtocol {
    struct Stub: Sendable {
        var statusCode = 200
        var body = Data()
        var error: URLError?
    }

    nonisolated(unsafe) static var stub = Stub()
    nonisolated(unsafe) static var lastRequest: URLRequest?
    nonisolated(unsafe) static var lastBody: Data?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lastRequest = request
        // URLSession moves the body into a stream before protocols see it.
        Self.lastBody = request.httpBody ?? request.httpBodyStream.map(Self.readAll)
        if let error = Self.stub.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }
        let response = HTTPURLResponse(url: request.url!, statusCode: Self.stub.statusCode, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Self.stub.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    private static func readAll(_ stream: InputStream) -> Data {
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)
        while stream.hasBytesAvailable {
            let count = stream.read(&buffer, maxLength: buffer.count)
            if count <= 0 { break }
            data.append(buffer, count: count)
        }
        return data
    }
}

private final class BundleToken {}

/// API integration: `RemoteMovieService` + `APIClient` against RECORDED
/// responses of the real Movie Explorer API (MovieExplorerTests/Fixtures,
/// saved with curl on 2026-11-25). If the API changes a field name or type,
/// these fail here, not in a user's app.
/// `.serialized`: the stub is shared, so these run one at a time.
@Suite("APIClient + RemoteMovieService", .serialized)
struct APIClientTests {
    private let service: RemoteMovieService

    init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        let client = APIClient(baseURL: URL(string: "http://127.0.0.1:8000/api/v1/")!,
                               session: URLSession(configuration: configuration))
        service = RemoteMovieService(client: client)
        StubURLProtocol.stub = .init()
        StubURLProtocol.lastRequest = nil
        StubURLProtocol.lastBody = nil
    }

    private func fixture(_ name: String) throws -> Data {
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: name, withExtension: "json"))
        return try Data(contentsOf: url)
    }

    @Test("a recorded page of movies decodes and maps")
    func moviesPage() async throws {
        StubURLProtocol.stub = .init(body: try fixture("movies_page"))

        let page = try await service.movies(search: "sci fi", limit: 2, offset: 0)

        #expect(page.total == 16)
        #expect(page.items.map(\.title) == ["Harbor of Glass", "Aurora Protocol"])
        let movie = page.items[1].toDomain()
        #expect(movie.releaseYear == "2026")
        #expect(movie.genres == ["Sci-Fi", "Thriller"])
        #expect(movie.posterURL?.host() == "picsum.photos")
        let url = try #require(StubURLProtocol.lastRequest?.url)
        #expect(url.path() == "/api/v1/movies")
        #expect(url.query()?.contains("search=sci%20fi") == true)
    }

    @Test("a recorded movie detail decodes")
    func detail() async throws {
        StubURLProtocol.stub = .init(body: try fixture("movie_detail"))

        let movie = try await service.movieDetails(id: 1)

        #expect(movie.title == "Aurora Protocol")
        #expect(movie.rating == 8.2)
        #expect(movie.isFavorite == false)
    }

    @Test("404: the API's own sentence")
    func notFound() async throws {
        StubURLProtocol.stub = .init(statusCode: 404, body: try fixture("error_404"))

        await #expect(throws: AppError.server(message: "Movie with id 9999 was not found.", statusCode: 404)) {
            _ = try await service.movieDetails(id: 9999)
        }
    }

    @Test("409: the duplicate message is shown as it is")
    func conflict() async throws {
        StubURLProtocol.stub = .init(statusCode: 409, body: try fixture("error_409"))

        do {
            _ = try await service.createMovie(MovieDraft.fixture().toRequestDTO())
            Issue.record("Expected a 409")
        } catch let error as AppError {
            #expect(error.errorDescription == "A movie titled 'Aurora Protocol' from 2026 already exists (id 1).")
        }
    }

    @Test("422: FastAPI's list of field errors becomes 'field: message'")
    func validation() async throws {
        StubURLProtocol.stub = .init(statusCode: 422, body: try fixture("error_422"))

        do {
            _ = try await service.createMovie(MovieDraft.fixture().toRequestDTO())
            Issue.record("Expected a 422")
        } catch let error as AppError {
            #expect(error.errorDescription == "title: String should have at least 1 character")
        }
    }

    @Test("no server: .network")
    func offline() async {
        StubURLProtocol.stub = .init(error: URLError(.cannotConnectToHost))

        await #expect(throws: AppError.network) {
            _ = try await service.favorites(limit: 10, offset: 0)
        }
    }

    @Test("an unreadable body: .decoding")
    func badJSON() async {
        StubURLProtocol.stub = .init(body: Data(#"{"items": "not a list"}"#.utf8))

        await #expect(throws: AppError.decoding) {
            _ = try await service.movies(search: nil, limit: 10, offset: 0)
        }
    }

    @Test("create sends POST with the API's camelCase keys")
    func createBody() async throws {
        StubURLProtocol.stub = .init(statusCode: 201, body: try fixture("movie_detail"))

        _ = try await service.createMovie(MovieDraft.fixture(title: "Body Check").toRequestDTO())

        #expect(StubURLProtocol.lastRequest?.httpMethod == "POST")
        let body = try #require(StubURLProtocol.lastBody)
        let json = try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any])
        #expect(json["title"] as? String == "Body Check")
        #expect(json["releaseYear"] as? Int == 2026)
        #expect(json["posterUrl"] is String) // not "posterURL" and not "poster_url"
    }

    @Test("delete expects 204 and an empty body")
    func delete() async throws {
        StubURLProtocol.stub = .init(statusCode: 204)

        try await service.deleteMovie(id: 7)

        #expect(StubURLProtocol.lastRequest?.httpMethod == "DELETE")
        #expect(StubURLProtocol.lastRequest?.url?.path() == "/api/v1/movies/7")
    }
}
