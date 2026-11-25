# Learning Notes

A tour of the iOS/Swift concepts MovieExplorer demonstrates, with pointers to where each lives. Read alongside the per-phase summaries.

## Architecture & patterns

- **Clean layered architecture** — App → Feature → Domain ← Data → Core. Dependencies point at domain protocols. See [`ARCHITECTURE.md`](ARCHITECTURE.md).
- **MVVM with `@Observable`** — `@MainActor @Observable` view models expose read-only state and intent methods. (`Feature/*/*ViewModel.swift`)
- **Repository pattern** — `MovieRepository` / `SettingsRepository` protocols in the domain; implementations in `Data/Repository`.
- **Use cases** — one `Sendable` struct per intent using `callAsFunction` (`Domain/UseCase`).
- **Dependency injection** — a single composition root, `AppEnvironment`, with view-model factories; injected via `.environment`.
- **Model-per-layer + mappers** — `MovieDTO` (Codable) ↔ `Movie` (domain) ↔ `FavoriteMovie` (`@Model`).

## SwiftUI

- **App lifecycle** — `App`/`WindowGroup`; `@State`-owned view models created lazily in `.task`.
- **`TabView` + per-tab `NavigationStack`** with a type-safe `Route` enum (`App/RootView.swift`, `Core/Navigation`).
- **Environment injection & reads** — `.environment(_:)` + `@Environment(Type.self)` for `@Observable` objects.
- **Explicit state rendering** — `switch viewModel.state` over enums (loading/empty/loaded/error/idle/noResults).
- **`.refreshable`, `.searchable`, `Form`/`Picker`, `.onDelete`** — native affordances.
- **`AsyncImage`** wrapped in `PosterImage` with placeholder + failure handling.
- **`preferredColorScheme`** driven by observed settings.
- **Design system** — tokens (`Theme`, colors, typography) + reusable components (`MovieCard`, `MovieRow`, `RatingBadge`, `GenreChip`, `FavoriteButton`, state views). Dynamic Type via system text styles.

## Concurrency (Swift 6)

- **Swift 6 language mode**, strict concurrency, `SWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated`.
- **`@MainActor` vs `Sendable`** — UI types are main-actor; domain/data value types are `Sendable`.
- **`async/await`, `Task`, `async let`** — one-shot loads; concurrent load + observe in a single `.task`.
- **`actor` & `@ModelActor`** — `SettingsStore` (UserDefaults) and `FavoritesStore` (SwiftData context) run off the main actor.
- **`AsyncStream`** — favorites and settings change feeds; manual continuation management in the stores.
- **Debounce** — Combine `debounce`/`removeDuplicates` for search, bridged back to `async/await`.

## Persistence

- **SwiftData** — `@Model`, `ModelContainer`, `ModelContext`, `FetchDescriptor`, `#Predicate`, `SortDescriptor`; in-memory container for tests.
- **`UserDefaults` behind a store** — preferences never read from `UserDefaults` in views.

## Networking (fake, swappable)

- **Protocol service + fake impl** — `MovieService` / `FakeMovieService`, bundled JSON decoded with `Codable`, simulated latency, an error toggle. A real `URLSession` client could drop in with no caller changes.

## Testing

- **Swift Testing** with protocol fakes, in-memory SwiftData, isolated `UserDefaults`, and injectable debounce. See [`TESTING.md`](TESTING.md).

## Tooling

- **File-system synchronized groups** (Xcode 16+): files are added to the target by existing on disk.
- **GitHub Actions CI** building + testing on a simulator.

## Phase 5 — Talking to a Real API

- **One error vocabulary.** `APIClient` is the only place that sees `URLError`, status codes and `DecodingError`; everything above it sees `AppError`. The UI shows `errorDescription`, which for server errors is the API's own sentence.
- **Error bodies have shapes too.** FastAPI's `detail` is a string for the app's own errors and a list of `{loc, msg}` for validation errors; a custom `init(from:)` decodes both.
- **The server is the source of truth.** Favorites used to live in SwiftData on the phone; now one list is shared by every device. Writes go to the server first; the in-memory copy changes only when the server said yes.
- **Keeping screens in sync without a database:** `Broadcast` (an actor holding a value + `AsyncStream` continuations) is Swift's version of Kotlin's `MutableStateFlow`.
- **`async let`** starts two requests at once (`trendingMovies()` loads movies and favorites together); `try await (a, b)` waits for both.
- **Contract tests:** JSON recorded from the real API, decoded by the app's own code in a unit test, so an API change breaks a test before it breaks the app.
- **ATS:** `NSAllowsLocalNetworking` allows plain http only for local addresses, the safe way to develop against a laptop server.
