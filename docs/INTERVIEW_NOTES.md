# Interview Notes

Q&A tailored to MovieExplorer — the kind of questions this codebase prepares you to answer.

## Architecture

**Why MVVM + use cases + repositories instead of putting logic in the view?**
Separation of concerns and testability. Views render state; view models orchestrate; use cases hold single intents; repositories hide data sources. Each layer is unit-testable with fakes, and swapping the fake API for real networking touches only the data layer.

**What is the composition root and why have one?**
`AppEnvironment` is the single place that constructs and wires concrete dependencies, then vends view models via factories. Views receive dependencies instead of creating them — no singletons, easy fakes in tests.

**How is navigation type-safe?**
A `Route` enum drives `navigationDestination(for:)`, so the compiler forces every destination to be handled. Each tab owns a `Router` (an `@Observable` path), keeping back stacks independent.

**Why separate DTO, domain, and `@Model` types?**
Each has a different job (wire format, app logic, persistence) and a different lifetime. Keeping them separate with mappers stops JSON keys or SwiftData context-binding from leaking into the UI.

## Concurrency (Swift 6)

**How do you use SwiftData with strict concurrency?**
`ModelContext` isn't `Sendable`. A `@ModelActor` (`FavoritesStore`) owns the context on its own executor; it maps `@Model` → `Sendable` domain values before returning, so nothing context-bound crosses actor boundaries.

**`@MainActor` vs `Sendable` — when each?**
UI-facing types (view models, `Router`) are `@MainActor`. Shared value types that cross actors (`Movie`, `AppSettings`, DTOs) are `Sendable`. The project defaults to non-isolated and opts specific types into `@MainActor`.

**Why observe favorites/settings as streams instead of fetching?**
Single source of truth. A change in the store propagates to every screen through an `AsyncStream`, so a favorite toggled on Details updates the Home heart and the Favorites list with no manual cache invalidation.

**Combine or async/await?**
async/await for one-shot work; Combine only for continuous reactive streams. The single Combine use is search debounce (`debounce` + `removeDuplicates`), bridged back to an `async` search.

## SwiftUI

**How do you own a view model that needs injected dependencies?**
Store it in `@State` as an optional and create it in `.task` from the injected `AppEnvironment` (dependencies aren't available at `@State` init). Long-running observations re-subscribe on each appear.

**How does a setting change repaint the whole app?**
`SettingsStore` persists it to `UserDefaults` and streams `AppSettings`; `RootView` observes and applies `preferredColorScheme`. Global effect from local, observed state.

**How do you keep posters working offline?**
Movie data is bundled JSON; only the poster image is remote. `PosterImage` shows a placeholder on failure, so the app is fully usable without a network.

## Testing

**How do you test async and persistence code reliably?**
Protocol fakes for use cases/view models; in-memory `ModelContainer` for SwiftData; unique `UserDefaults` suites for settings; injectable debounce interval for search. Assert state transitions, not implementation details.

## Tradeoffs

**What would you change for production?**
Swap `FakeMovieService` for a real `URLSession` client (no caller changes), add pagination and image caching, richer detail data, snapshot/UI tests, real localization, and analytics/error reporting. See [`ROADMAP.md`](ROADMAP.md).
