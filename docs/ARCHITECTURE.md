# Architecture

MovieExplorer uses a clean, layered architecture with a single, one-directional data flow. The goal is a production-inspired structure that stays easy to follow — not enterprise ceremony.

```
SwiftUI View → @Observable ViewModel → UseCase → Repository → FakeMovieService / SwiftData / UserDefaults
       ↑___________________________ state / AsyncStream ___________________________|
```

## Layers

| Layer | Folder | Responsibility | Depends on |
|-------|--------|----------------|------------|
| **App** | `App/` | Entry point, environment injection, tab + navigation host | Feature, DI |
| **Feature** | `Feature/*` | One folder per screen: `View` + `@Observable ViewModel` + `State` | Domain, Core (design system) |
| **Domain** | `Domain/*` | `Movie`/`AppSettings` models, repository **protocols**, use cases | — (pure, no UIKit/SwiftUI) |
| **Data** | `Data/*` | Repository **implementations** + DTO/@Model ↔ domain mappers | Domain, Core |
| **Core** | `Core/*` | Networking (fake API), Persistence (SwiftData), Storage (settings), Design system, Navigation, Common | Domain (types only) |
| **DI** | `DI/` | `AppEnvironment` composition root | everything |

Dependencies point **inward**: features and data depend on the domain's protocols, never the reverse. The domain layer imports only `Foundation`.

## Key rules

1. **Views are declarative and mostly stateless.** They render `viewModel.state` and forward intents (`load()`, `toggleFavorite(_:)`, `queryChanged(_:)`). No business logic in views.
2. **View models are `@MainActor @Observable`** and expose **read-only** state (`private(set)`). They orchestrate use cases and map results into an explicit state enum.
3. **Use cases are thin, single-purpose, `Sendable` structs** (`callAsFunction`) over repositories. They hold small rules (e.g. "blank search query → no results").
4. **Repositories hide data sources behind domain protocols.** `MovieRepository` unifies the fake network and the SwiftData favorites store; `SettingsRepository` hides `UserDefaults`.
5. **A model per layer, with mappers:** `MovieDTO` (Codable) ↔ `Movie` (domain) ↔ `FavoriteMovie` (`@Model`). No type leaks across a boundary it shouldn't.
6. **Single source of truth.** Favorites and settings are *observed* as `AsyncStream`s; the network never pushes favorite state. Toggling anywhere updates everywhere.
7. **Type-safe navigation.** A `Route` enum + `navigationDestination(for:)`; each tab owns a `Router` and its own back stack. Details is always pushed.
8. **Explicit async states.** Every async surface models loading / success / empty / error (search adds idle / no-results).
9. **Concurrency:** UI types are `@MainActor`; domain/data value types are `Sendable`; off-main work (fake API, SwiftData, settings) runs on non-main executors — SwiftData via a `@ModelActor`, settings via an `actor`.

## Concurrency model

- `SWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated` — types are non-isolated by default, so domain/data/service types are `Sendable`; only UI types opt into `@MainActor`.
- `FavoritesStore` is a `@ModelActor`: it owns a `ModelContext` off the main actor and maps `@Model` → `Sendable` domain values before anything crosses back.
- `SettingsStore` is an `actor` wrapping `UserDefaults`.
- Cross-boundary change feeds are `AsyncStream<[Movie]>` / `AsyncStream<AppSettings>`; view models consume them on the main actor.

## Dependency injection

`AppEnvironment` is the one composition root. It constructs services → stores → repositories → use cases, exposes **view-model factories** (`makeHomeViewModel()`, …), and is injected via `.environment`. Tests build an `AppEnvironment` (or view models) from protocol fakes — no singletons, no service locators.

## Why not `@Query` for favorites?

`@Query` couples a view directly to SwiftData, which breaks rule #4 (repositories hide data sources) and makes the view hard to test. Instead the `@ModelActor` store publishes an `AsyncStream`, consumed through a use case — the same observation pattern used for settings.

## SwiftData → Core Data

See the mapping table in the main [README](../README.md#swiftdata--core-data-note). SwiftData is built on Core Data, so a migration or interop path exists without changing the domain layer.
