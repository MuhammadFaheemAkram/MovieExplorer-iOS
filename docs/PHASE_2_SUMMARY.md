# Phase 2 — Models + Fake API + Repository + Home

> Beginner-to-intermediate friendly write-up of what shipped in Phase 2 and the iOS concepts it introduces.

---

## 🎯 Phase Goal

Phase 1 built the skeleton; Phase 2 makes it **do something**. The goal is to get real data flowing all the way from a data source to the screen, through a production-shaped pipeline:

```
View → ViewModel → UseCase → Repository → Service (fake API) → JSON
```

Every layer has one job, and each is replaceable. The network is faked (bundled JSON + simulated latency), but the seams are real: a live `URLSession` client could drop in behind `MovieService` without any other layer noticing. This phase is where the app's architecture stops being theory and starts carrying data.

---

## 🧱 What Was Implemented

- **Models + mapping**
  - `Movie` — domain model (plain `Sendable` value type).
  - `MovieDTO` — `Codable` network model with `CodingKeys` (snake_case → camelCase).
  - `MovieDTO.toDomain()` — the DTO→domain mapper (in the data layer).
- **Fake network layer**
  - `MovieService` protocol + `FakeMovieService` (bundled `trending_movies.json`, `Task.sleep` latency, a `shouldThrowError` toggle).
  - `trending_movies.json` — 12 demo movies with poster/backdrop URLs, ratings, genres.
- **Repository**
  - `MovieRepository` protocol (domain layer) + `MovieRepositoryImpl` (maps DTOs → domain). Favorites methods are stubbed until Phase 3.
- **Use cases** — `GetTrendingMoviesUseCase`, `SearchMoviesUseCase` (owns the empty-query rule), `GetMovieDetailsUseCase`.
- **DI** — `AppEnvironment` now wires `FakeMovieService → MovieRepositoryImpl → use cases`, and vends `makeHomeViewModel()`.
- **Home feature**
  - `HomeState` (loading / empty / loaded / error), `HomeViewModel` (`@MainActor @Observable`, `load` / `refresh` / `toggleFavorite`).
  - `HomeView` — 2-column `LazyVGrid`, pull-to-refresh, and all four states.
- **Design-system components** — `PosterImage` (AsyncImage wrapper), `RatingBadge`, `FavoriteButton`, `MovieCard`.
- **Testing** — a `MovieExplorerTests` target (Swift Testing) with a `FakeMovieRepository`, covering the trending/search use cases and `HomeViewModel` success/empty/error/toggle. A **shared scheme** was added so `xcodebuild test` (and CI) can run the suite.

Verified on the simulator: Home loads and displays the trending grid.

---

## 🍏 iOS / Swift Concepts Demonstrated

- **`Codable` + `CodingKeys`** — decoding JSON and mapping snake_case keys to Swift names.
- **Model separation & mapping** — DTO vs domain model, with a mapper between them; why the UI never sees a DTO.
- **The repository pattern** — a protocol seam that hides data sources from features.
- **Use cases** — single-purpose types (with `callAsFunction`) that keep view models thin.
- **`async/await` across actor boundaries** — non-isolated service/repository work hopping back to a `@MainActor` view model; `Sendable` domain types crossing the boundary safely.
- **State machines for UI** — an enum (`HomeState`) that makes loading/empty/loaded/error explicit and mutually exclusive.
- **`@Observable` view models** with `private(set)` state and intent methods.
- **`LazyVGrid`**, **`AsyncImage`** (phase-based placeholder/failure), and **`.refreshable`**.
- **Protocol-based dependency injection** through a composition root and view-model factories.
- **Swift Testing** — `@Suite`, `@Test`, `#expect`, `@MainActor` test suites, and protocol fakes with call spies.
- **Xcode project mechanics** — adding a unit-test target with a `TEST_HOST`, and why the test target must share the app's platform settings.

---

## 🔁 Data Flow (this phase)

```
HomeView
  │  .task → load()      .refreshable → refresh()
  ▼
HomeViewModel  (@MainActor, @Observable; state: HomeState)
  ▼
GetTrendingMoviesUseCase
  ▼
MovieRepository (protocol)  ──►  MovieRepositoryImpl
  ▼                                   │ maps [MovieDTO] → [Movie]
MovieService (protocol)     ──►  FakeMovieService
  ▼                                   │ Task.sleep + decode
trending_movies.json  ──────────────►┘
  ▲
  └─ state = .loaded([Movie])  ──►  LazyVGrid of MovieCard  (back up to the View)
```

---

## 📁 Important Files Added

| File | Purpose |
|------|---------|
| `Domain/Model/Movie.swift` | Domain model used by features and UI. |
| `Core/Networking/MovieDTO.swift` | `Codable` network model + `CodingKeys`. |
| `Core/Networking/MovieService.swift` | Service protocol (the network contract). |
| `Core/Networking/FakeMovieService.swift` | Bundled-JSON implementation with latency + error toggle. |
| `Core/Networking/Resources/trending_movies.json` | 12 demo movies. |
| `Data/Mapper/MovieDTOMapper.swift` | `MovieDTO.toDomain()` mapping. |
| `Domain/Repository/MovieRepository.swift` | Repository protocol. |
| `Data/Repository/MovieRepositoryImpl.swift` | Network-backed repository (favorites stubbed). |
| `Domain/UseCase/GetTrendingMoviesUseCase.swift` | Trending use case. |
| `Domain/UseCase/SearchMoviesUseCase.swift` | Search use case (empty-query rule). |
| `Domain/UseCase/GetMovieDetailsUseCase.swift` | Details use case. |
| `Feature/Home/HomeState.swift` | Home UI state enum. |
| `Feature/Home/HomeViewModel.swift` | Home view model. |
| `Feature/Home/HomeView.swift` | Home grid + states + refresh. |
| `Core/DesignSystem/PosterImage.swift` | AsyncImage wrapper. |
| `Core/DesignSystem/RatingBadge.swift` | Rating pill. |
| `Core/DesignSystem/FavoriteButton.swift` | Heart toggle. |
| `Core/DesignSystem/MovieCard.swift` | Grid card. |
| `MovieExplorerTests/**` | Fakes + Swift Testing suites. |
| `…/xcshareddata/xcschemes/MovieExplorer.xcscheme` | Shared scheme (runs tests; used by CI). |

---

## 🧩 Important Types Added

| Type | Kind | Responsibility | Layer / why |
|------|------|----------------|-------------|
| `Movie` | `struct` (`Sendable`) | Domain movie used by UI/logic | Domain — the app's shared vocabulary |
| `MovieDTO` | `Codable struct` | Mirror the JSON shape | Networking — isolates wire format |
| `MovieService` | `protocol` | Network contract | Networking — enables fake↔real swap |
| `FakeMovieService` | `final class` | Serve bundled JSON w/ latency | Networking — the current implementation |
| `MovieRepository` | `protocol` | Hide data sources | Domain — the feature-facing seam |
| `MovieRepositoryImpl` | `final class` | Map DTOs → domain | Data — concrete repository |
| `GetTrendingMoviesUseCase` / `SearchMoviesUseCase` / `GetMovieDetailsUseCase` | `struct` | One user intent each | Domain — keep view models thin |
| `HomeState` | `enum` | Explicit Home UI state | Feature/Home |
| `HomeViewModel` | `@MainActor @Observable class` | Drive Home, expose read-only state | Feature/Home |
| `PosterImage` / `RatingBadge` / `FavoriteButton` / `MovieCard` | `View` | Reusable UI | DesignSystem |
| `FakeMovieRepository` | `final class` (tests) | Configurable fake + spies | Test support |

---

## 🌱 Folder Structure Changes

No new top-level folders — Phase 1 scaffolded them all. Phase 2 **populated** `Core/Networking` (+ a `Resources/` subfolder for JSON), `Domain/Model`, `Domain/Repository`, `Domain/UseCase`, `Data/Mapper`, `Data/Repository`, and `Feature/Home`, and added a new sibling **`MovieExplorerTests/`** target folder (with a `Support/` subfolder).

---

## 🎤 Interview Notes

**Q: Why separate `MovieDTO` and `Movie`?**
A: The DTO mirrors an external contract (JSON keys, optionals, formats) you don't control; the domain model is what your app wants to work with. Mapping between them means an API change is absorbed in one mapper instead of rippling through the UI.

**Q: What does the repository buy you if there's only a fake service today?**
A: It's the swap point. Callers depend on `MovieRepository`; whether the data comes from a fake, `URLSession`, or a cache is invisible to them. It also merges concerns later (network + favorites) behind one interface.

**Q: Why use cases instead of calling the repository from the view model?**
A: They give each user intent a named, testable unit and a place for small rules (e.g. "empty query returns nothing") so that logic isn't duplicated across view models.

**Q: How do you model async screen state?**
A: With an enum (`loading`/`empty`/`loaded`/`error`). The view becomes a `switch` over state, which makes impossible states unrepresentable and the UI easy to reason about.

**Q: Why is `Movie` `Sendable` but `HomeViewModel` `@MainActor`?**
A: `Movie` crosses actor boundaries (returned from background work), so it must be safe to share. The view model touches UI state, so it's pinned to the main actor.

**Q: What's a `TEST_HOST` and why did the test target first build for macOS?**
A: `TEST_HOST` tells a unit-test bundle which app process to inject into. The target initially had no platform constraints, so with `SDKROOT = auto` it resolved to macOS; giving it the app's iOS `SUPPORTED_PLATFORMS` fixed the host path.

---

## 📝 Learning Checklist

- ✅ Decode bundled JSON with `Codable` + `CodingKeys`
- ✅ Map DTO → domain models
- ✅ Design a protocol service and a fake implementation
- ✅ Implement the repository pattern
- ✅ Write use cases as thin wrappers
- ✅ Wire dependencies in a composition root
- ✅ Model UI state with an enum and drive it from an `@Observable` view model
- ✅ Build a `LazyVGrid` with `AsyncImage`, rating/heart overlays, and `.refreshable`
- ✅ Add a Swift Testing target and write async + `@MainActor` tests with fakes
- ⬜ Persist favorites with SwiftData (Phase 3)
- ⬜ Debounce search input (Phase 4)

---

## 🚀 Future Improvements

- **Phase 3** replaces the favorites stubs with a SwiftData store, wires the details screen, and makes the heart toggle authoritative (favorites observed as the single source of truth).
- The `toggleFavorite` optimistic local flip becomes a `ToggleFavoriteUseCase` call.
- Consider caching decoded JSON and adding a genuine "searchable set" distinct from trending.
- A redacted/shimmer loading state for cards (currently a centered progress view).
- CI (`ios-ci.yml`) can now run `xcodebuild test` against the shared scheme (added in Phase 4).
