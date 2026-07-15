# Phase 3 — SwiftData Favorites + Details

> Beginner-to-intermediate friendly write-up of what shipped in Phase 3, why, and the iOS concepts it demonstrates.

---

## 🎯 Phase Goal

Phase 2 could fetch and show trending movies but nothing was *saved*. Phase 3 adds the app's **local persistence** and its first **detail screen**:

- Favorites are stored on-device with **SwiftData** and survive relaunches.
- The Favorites screen works **fully offline** — it reads from the local store, never the network.
- Favorites are the **single source of truth**: toggling a heart anywhere (Home card or Details) updates everywhere, live.
- Tapping a movie opens a **Details** screen with its own loading/error states.

This is where the "repository hides the data source" idea pays off: the view models don't know or care that favorites live in SwiftData — they just observe a stream of domain `Movie` values.

---

## 🧱 What Was Implemented

- **Persistence (`Core/Persistence`)**
  - `FavoriteMovie` — a SwiftData `@Model` storing the full movie payload (so favorites render offline).
  - `PersistenceController` — a `ModelContainer` factory, with an `inMemory` option for tests.
  - `FavoritesStore` — a `@ModelActor` that owns the `ModelContext` on its own executor (off the main actor), and publishes favorite changes through an `AsyncStream`.
- **Mapping (`Data/Mapper/FavoriteMovieMapper`)** — `@Model` ↔ domain `Movie` (a `FavoriteMovie` always maps to `isFavorite = true`).
- **Domain use cases** — `ObserveFavoritesUseCase` (streams favorites) and `ToggleFavoriteUseCase`.
- **Repository** — `MovieRepositoryImpl` now implements the favorites methods by delegating to `FavoritesStore` and forwarding its stream.
- **Favorites feature** — `FavoritesState`, `FavoritesViewModel` (observes the store), and `FavoritesView` (offline list, swipe-to-delete, tap-through to details).
- **Details feature** — `MovieDetailsState`, `MovieDetailsViewModel` (loads by id from the route, keeps `isFavorite` in sync), and `MovieDetailsView` (backdrop hero, rating, genre chips, overview, persisted favorite toggle).
- **Home reflects favorites** — `HomeViewModel` observes favorites and overlays `isFavorite` onto the trending movies, so the card hearts are always correct and update live.
- **Navigation** — `RootView` now routes `Route.movieDetails(id:)` to the real `MovieDetailsView`.
- **Design system** — added `MovieRow` and `GenreChip`.
- **Tests** — `FavoritesStoreTests` (in-memory container) and `MovieDetailsViewModelTests`; `HomeViewModelTests` updated.

After Phase 3: favorite/unfavorite works, favorites persist and show offline, and details open from any list.

---

## 🍏 iOS / Swift Concepts Demonstrated

Only concepts introduced this phase:

- **SwiftData** — `@Model`, `ModelContainer`, `ModelContext`, `FetchDescriptor`, `#Predicate`, `SortDescriptor`, and an in-memory container for tests.
- **`@ModelActor`** — a Swift `actor` that owns a `ModelContext` on a dedicated executor, keeping all persistence work off the main actor and serialized.
- **Actors & isolation** — why the `@Model` (context-bound, non-`Sendable`) is mapped to a `Sendable` domain `Movie` *inside* the actor before crossing back to the UI.
- **`AsyncStream` as a change feed** — manually managed continuations let the store push a fresh snapshot to every observer after each write.
- **Observation-driven UI** — Home/Details layer favorite state from the stream rather than mutating local copies, so SwiftData stays the single source of truth.
- **Structured concurrency in views** — `async let` runs "load" and "observe favorites" concurrently inside one `.task`, both cancelled automatically when the view disappears.
- **List affordances** — `.onDelete` swipe-to-delete wired to a view-model intent.

---

## 🔁 Data Flow

Favorites (write + observe):

```
Card / Details heart ─▶ ViewModel.toggleFavorite ─▶ ToggleFavoriteUseCase
      ─▶ MovieRepository ─▶ FavoritesStore (@ModelActor): insert/delete + save
                                   │
                                   ▼  (re-query + yield snapshot)
      AsyncStream<[Movie]> ─▶ ObserveFavoritesUseCase ─▶ ViewModel state ─▶ UI updates
```

Details (read):

```
Route.movieDetails(id) ─▶ MovieDetailsView(.task) ─▶ MovieDetailsViewModel.load()
      ─▶ GetMovieDetailsUseCase ─▶ Repository ─▶ FakeMovieService ─▶ .loaded(Movie)
      (favorite state layered in from the observed favorites stream)
```

---

## 📁 Important Files Added

| File | Purpose |
|------|---------|
| `Core/Persistence/FavoriteMovie.swift` | SwiftData `@Model` for a favorited movie. |
| `Core/Persistence/PersistenceController.swift` | `ModelContainer` factory (+ in-memory for tests). |
| `Core/Persistence/FavoritesStore.swift` | `@ModelActor` single source of truth; streams favorites. |
| `Data/Mapper/FavoriteMovieMapper.swift` | `@Model` ↔ domain `Movie` mapping. |
| `Domain/UseCase/ObserveFavoritesUseCase.swift` | Streams the current favorites. |
| `Domain/UseCase/ToggleFavoriteUseCase.swift` | Adds/removes a favorite. |
| `Feature/Favorites/FavoritesState.swift` · `FavoritesViewModel.swift` · `FavoritesView.swift` | Offline favorites list with swipe-to-delete. |
| `Feature/Details/MovieDetailsState.swift` · `MovieDetailsViewModel.swift` · `MovieDetailsView.swift` | Movie details screen. |
| `Core/DesignSystem/MovieRow.swift` · `GenreChip.swift` | Reusable row and genre pill. |
| `MovieExplorerTests/FavoritesStoreTests.swift` · `MovieDetailsViewModelTests.swift` | New test suites. |

---

## 🧩 Important Types Added

| Type | Kind | Responsibility | Why it lives here |
|------|------|----------------|-------------------|
| `FavoriteMovie` | `@Model` class | Persisted favorite row | `Core/Persistence` — SwiftData detail, never leaves it |
| `FavoritesStore` | `@ModelActor` actor | Owns the context; reads/writes/streams favorites | `Core/Persistence` — the single source of truth |
| `PersistenceController` | caseless `enum` | Builds the `ModelContainer` | `Core/Persistence` |
| `ObserveFavoritesUseCase` / `ToggleFavoriteUseCase` | `Sendable` structs | Favorite intents over the repository | `Domain/UseCase` |
| `FavoritesViewModel` / `MovieDetailsViewModel` | `@MainActor @Observable` | Screen state + intents | `Feature/*` — UI state |
| `FavoritesState` / `MovieDetailsState` | enums | Explicit screen states | `Feature/*` |
| `MovieRow` / `GenreChip` | `View` | Reusable UI | `Core/DesignSystem` |

---

## 🌱 Folder Structure Changes

`Core/Persistence/` and `Feature/Details/` are now populated (their placeholders removed). No new top-level folders — Phase 3 filled in the ones scaffolded in Phase 1.

---

## 🎤 Interview Notes

**Q: How do you use SwiftData safely with Swift 6 strict concurrency?**
A: `ModelContext` isn't `Sendable` and is tied to an actor. `@ModelActor` gives a background actor its own context/executor; all reads/writes run there, and results are mapped to a `Sendable` domain type before leaving the actor.

**Q: Why observe favorites instead of returning `isFavorite` from the network fetch?**
A: Single source of truth. The network doesn't know what's favorited — the local store does. Observing a stream means a toggle updates every screen live, with no manual cache-invalidation.

**Q: How does `FavoritesStore` turn writes into a live stream without Combine or `@Query`?**
A: It keeps a set of `AsyncStream.Continuation`s. On subscribe it yields the current snapshot; after each `save()` it re-queries and yields to all continuations. Terminated streams remove their continuation.

**Q: Why not use `@Query` in the view?**
A: `@Query` couples the view directly to SwiftData, breaking the "repository hides the data source" rule. Going through a use case + repository keeps the view testable and the persistence swappable.

**Q: How is `SwiftData` related to Core Data?**
A: It's built on Core Data — `@Model`→entity, `ModelContainer`→`NSPersistentContainer`, `#Predicate`→`NSPredicate`. See the README's mapping table.

---

## 📝 Learning Checklist

- ✅ Define a SwiftData `@Model` and a `ModelContainer` factory
- ✅ Use `@ModelActor` for off-main persistence under Swift 6
- ✅ Map `@Model` ↔ domain across the actor boundary
- ✅ Publish store changes with `AsyncStream` continuations
- ✅ Observe a stream from an `@Observable` view model
- ✅ Build a details screen driven by a route id
- ✅ Swipe-to-delete via `.onDelete`
- ✅ Test SwiftData with an in-memory `ModelContainer`
- ⬜ Debounced search with `AsyncStream`/Combine (Phase 4)
- ⬜ `@AppStorage`-backed settings (Phase 4)

---

## 🚀 Future Improvements

- Phase 4: debounced Search, the Settings screen, remaining test suites, and CI.
- Consider a lightweight animation when a favorite is added/removed.
- Consider de-duplication via a SwiftData unique constraint (`#Unique`) instead of a fetch-before-insert check.
- Add a `FavoritesViewModel` observation test (currently covered indirectly by `FavoritesStoreTests` + runtime verification).
