# Testing

MovieExplorer uses **Swift Testing** (`@Test`, `#expect`, `@Suite`) with protocol-based fakes. Tests are fast, deterministic, and require no network.

## Running

- Xcode: **⌘U** with the `MovieExplorer` scheme.
- Command line:

```bash
xcodebuild test \
  -project MovieExplorer.xcodeproj \
  -scheme MovieExplorer \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

CI runs the same command on every push/PR (see [`.github/workflows/ios-ci.yml`](../.github/workflows/ios-ci.yml)).

## What's covered (21 tests, 8 suites)

| Suite | What it verifies |
|-------|------------------|
| `GetTrendingMoviesUseCase` | Returns the repository's movies; propagates errors. |
| `SearchMoviesUseCase` | Case-insensitive title filtering; blank query short-circuits without hitting the repo. |
| `HomeViewModel` | loading → loaded / empty / error; toggle persists through the repository. |
| `MovieDetailsViewModel` | loading → loaded on success; error on failure. |
| `FavoritesStore` | Insert / read / remove; newest-first ordering; `observe()` emits current + changes. |
| `ToggleFavoriteUseCase` | End-to-end add then remove via the real repository + in-memory store. |
| `SettingsStore` | Defaults; persists + emits theme/language; values survive a new store instance. |
| `SearchViewModel` | Blank → idle; debounced query → results / no-results. |

## Techniques

- **Protocol fakes.** `FakeMovieRepository` provides canned results and call spies (`toggleCallCount`, `lastSearchQuery`) so use cases and view models are tested in isolation. A `Movie.fixture(...)` factory keeps tests focused on behaviour.
- **A fake server (Phase 5).** `FakeMovieService` is an in-memory `MovieService` (an actor) that behaves like the API: favorites newest first, delete removes the favorite. The REAL `MovieRepositoryImpl` is tested on top of it.
- **Recorded API responses (Phase 5).** `MovieExplorerTests/Fixtures/*.json` were saved from the running API with `curl`. `APIClientTests` feeds them through a `URLProtocol` stub to `RemoteMovieService`, so a renamed field or a changed error shape fails a test, not the app. These tests are `.serialized` because the stub is shared.
- **Isolated `UserDefaults`.** `SettingsStore(suiteName:)` uses a unique suite per test, cleaned up afterwards, so device defaults are never touched.
- **Reliable async debounce tests.** `SearchViewModel` takes an injectable `debounceMilliseconds` (tiny in tests); synchronous outcomes (blank → idle) are asserted directly, timed ones after a generous wait.
- **`@MainActor` suites** for view models, since they're main-actor isolated.

## Adding a test

1. Put it in `MovieExplorerTests/`; it's auto-added to the target (synchronized folder).
2. `@testable import MovieExplorer` to reach internal types.
3. Prefer a fake repository (or in-memory store) over real I/O.
4. Model the *behaviour* (state transitions, persistence), not the implementation.

## Not covered (yet)

UI/snapshot tests and a `FavoritesViewModel` observation test (its behaviour is covered indirectly by `FavoritesStore` + runtime verification). See [`ROADMAP.md`](ROADMAP.md).
