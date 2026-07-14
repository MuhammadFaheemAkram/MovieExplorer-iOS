# Phase 1 — Foundation

> Beginner-to-intermediate friendly write-up of what shipped in Phase 1, why, and the iOS concepts it demonstrates.

---

## 🎯 Phase Goal

Phase 1 lays the **foundation** every later feature stands on. Before writing any movie logic, a production-quality app needs:

- A correctly configured build (language mode, deployment target).
- A clear, layered **folder structure** so code has an obvious home.
- A small **design system** so every screen looks consistent.
- A **navigation** system that is type-safe from day one.
- A **composition root** for dependency injection so the app stays testable.
- An app **shell** (tabs) that runs end-to-end.

Getting these right up front is what separates a maintainable app from one that turns into spaghetti. Nothing here is movie-specific yet — it's the skeleton.

---

## 🧱 What Was Implemented

- **Xcode project configuration**
  - Swift 6 language mode (`SWIFT_VERSION = 6.0`) with strict concurrency.
  - `SWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated` so only UI types opt into `@MainActor` (matching the architecture) and domain/service types stay `Sendable`.
  - iOS 17.0 deployment target (confirmed).
- **Full folder structure** — `App`, `Core/*`, `Domain/*`, `Data/*`, `Feature/*`, `DI` (folders for later phases are scaffolded and kept in git).
- **Design system base** (`Core/DesignSystem`)
  - `Theme` — spacing, corner-radius, and icon-size constants.
  - Semantic **color** tokens (`Color+Tokens.swift`) and **typography** tokens (`Typography.swift`).
  - Reusable state views: `LoadingView`, `ErrorView` (message + retry), `EmptyStateView`.
- **Shared error type** — `AppError` in `Core/Common`.
- **Type-safe navigation** (`Core/Navigation`) — `Route` enum + `@Observable` `Router`.
- **Composition root** — `DI/AppEnvironment` (empty wiring for now), injected via the SwiftUI environment.
- **App shell** — `MovieExplorerApp` (`@main`) injects `AppEnvironment`; `RootView` hosts a `TabView` with **Home, Search, Favorites, Settings**, each in its **own `NavigationStack`** with its **own `Router`**, showing placeholder screens.
- **Docs & repo files** — this summary, the first `README.md`, plus `LICENSE`, `CONTRIBUTING`, `CODE_OF_CONDUCT`, `SECURITY`, `CHANGELOG`, and `.gitignore`.

The app **compiles, runs, and shows the four tabs**.

---

## 🍏 iOS / Swift Concepts Demonstrated

Only concepts actually introduced this phase:

- **Swift 6 language mode & concurrency isolation** — `@MainActor` for UI types, `Sendable` for shared value types, and choosing a project-wide default actor isolation.
- **Observation framework** — `@Observable` classes (`Router`, `AppEnvironment`) instead of `ObservableObject`/`@Published`.
- **SwiftUI app lifecycle** — the `App` protocol, `WindowGroup`, and `@State` for owned reference types.
- **Environment-based dependency injection** — `.environment(_:)` + `@Environment(Type.self)` for `@Observable` objects.
- **Type-safe navigation** — `NavigationStack(path:)` bound to an `[Route]`, with `navigationDestination(for:)`.
- **`TabView`** with per-tab navigation stacks (each tab owns its back stack).
- **Reusable SwiftUI components** and a token-based design system that supports Dynamic Type and light/dark automatically.
- **Enums for modelling** — `Route` and `AppError` as small, exhaustive, `Sendable` enums.
- **Xcode 16+ file-system synchronized groups** — files are added to the target just by existing on disk; non-source placeholders are excluded via a build-file exception set.

---

## 🔁 Data Flow (this phase)

Navigation is the only "flow" wired up so far:

```
User taps a tab ──▶ TabView selects a NavigationStack
                      │
                      ▼
              Router.path ([Route])  ◀── @Observable, per tab
                      │
                      ▼
      .navigationDestination(for: Route.self) ──▶ destination screen
```

The full data flow (`View → ViewModel → UseCase → Repository → FakeMovieService / SwiftData`) arrives with real features in Phase 2+.

---

## 📁 Important Files Added

| File | Purpose |
|------|---------|
| `App/MovieExplorerApp.swift` | `@main` entry point; creates and injects `AppEnvironment`. |
| `App/RootView.swift` | Tab shell; four `NavigationStack`s, each with its own `Router` and the shared route destination. |
| `Core/Common/AppError.swift` | App-wide, `Sendable` error vocabulary with user-facing messages. |
| `Core/DesignSystem/Theme.swift` | Layout constants (spacing, radius, icon sizes). |
| `Core/DesignSystem/Color+Tokens.swift` | Semantic color tokens. |
| `Core/DesignSystem/Typography.swift` | Semantic font tokens built on system text styles. |
| `Core/DesignSystem/LoadingView.swift` | Reusable loading state. |
| `Core/DesignSystem/ErrorView.swift` | Reusable error state with optional retry. |
| `Core/DesignSystem/EmptyStateView.swift` | Reusable empty/placeholder state. |
| `Core/Navigation/Route.swift` | Type-safe navigation destinations. |
| `Core/Navigation/Router.swift` | `@Observable` per-tab navigation state. |
| `DI/AppEnvironment.swift` | Composition root (DI). |
| `Feature/{Home,Search,Favorites,Settings}/*View.swift` | Placeholder tab screens. |

---

## 🧩 Important Types Added

| Type | Kind | Responsibility | Why it lives here |
|------|------|----------------|-------------------|
| `AppError` | `enum` (`Sendable`) | One error vocabulary for the whole app | `Core/Common` — shared by every layer |
| `Theme` | caseless `enum` | Layout constants namespace | `Core/DesignSystem` — pure UI concern |
| `Route` | `enum` (`Hashable, Sendable`) | Enumerates navigable destinations | `Core/Navigation` — the navigation contract |
| `Router` | `@MainActor @Observable final class` | Holds & mutates a tab's navigation path | `Core/Navigation` — drives `NavigationStack`, so it's UI state |
| `AppEnvironment` | `@MainActor @Observable final class` | Builds & vends dependencies | `DI` — the single composition root |
| `MovieExplorerApp` | `App` | Entry point; wires environment into the tree | `App` |
| `RootView` | `View` | Tab + navigation host | `App` |
| `LoadingView` / `ErrorView` / `EmptyStateView` | `View` | Standardised async-state UI | `Core/DesignSystem` — reused across features |

---

## 🌱 Folder Structure Changes

Introduced the entire top-level layout: `App/`, `Core/{Common,DesignSystem,Networking,Persistence,Storage,Navigation}`, `Domain/{Model,Repository,UseCase}`, `Data/{Mapper,Repository}`, `Feature/{Home,Search,Favorites,Details,Settings}`, and `DI/`. The default `ContentView.swift` was removed; the entry point moved into `App/`.

---

## 🎤 Interview Notes

**Q: Why `@Observable` instead of `ObservableObject`/`@Published`?**
A: `@Observable` (Observation framework, iOS 17+) tracks property access automatically, so views only re-render when properties they actually read change — less boilerplate and fewer invalidations than `@Published`.

**Q: Why give each tab its own `NavigationStack` and `Router`?**
A: Each tab should keep an independent back stack (a push in Home must not affect Search). Separate `Router` instances give isolated, testable navigation state.

**Q: What makes the navigation "type-safe"?**
A: Destinations are a `Route` enum, not strings. The compiler forces `navigationDestination(for:)` to handle every case, so a typo or missing destination is a build error, not a runtime surprise.

**Q: What is a composition root and why have one?**
A: A single place (`AppEnvironment`) where concrete implementations are constructed and wired. Views receive dependencies rather than creating them, which keeps the app testable (inject fakes) and decoupled.

**Q: How does dependency injection reach SwiftUI views?**
A: The `@Observable` `AppEnvironment` is placed in the environment with `.environment(_:)` and read with `@Environment(AppEnvironment.self)`.

**Q: What does `SWIFT_DEFAULT_ACTOR_ISOLATION` do?**
A: It sets the default actor isolation for types that don't specify one. We use `nonisolated` so domain/service types are `Sendable` by default and only UI types explicitly adopt `@MainActor` — matching the layered design.

---

## 📝 Learning Checklist

- ✅ Configure Swift 6 language mode & strict concurrency
- ✅ Understand `@MainActor` vs `Sendable` and default actor isolation
- ✅ Create `@Observable` state objects
- ✅ Inject dependencies through the SwiftUI environment
- ✅ Build a type-safe `Route`/`Router` navigation system
- ✅ Host per-tab `NavigationStack`s in a `TabView`
- ✅ Build reusable, Dynamic-Type-friendly design-system components
- ⬜ Decode bundled JSON through a protocol service (Phase 2)
- ⬜ Persist data with SwiftData (Phase 3)
- ⬜ Debounce input with `AsyncStream`/Combine (Phase 4)
- ⬜ Write Swift Testing suites with protocol fakes (Phase 2+)

---

## 🚀 Future Improvements

- Wire real feature data flow (`View → ViewModel → UseCase → Repository`) starting Phase 2.
- Replace the `movieDetails` navigation placeholder with the real details screen (Phase 3).
- Add a shared test target and CI (`ios-ci.yml`) once tests exist (Phase 2 / Phase 4).
- Consider a `Clock` abstraction and small shared extensions in `Core/Common` as needs emerge.
- Expand the design system with movie-specific components (`PosterImage`, `MovieCard`, `MovieRow`, `RatingBadge`, `GenreChip`).
