# 🎬 MovieExplorer

A learning-focused, production-inspired iOS app built with **SwiftUI**, **Swift 6**, and a clean, layered architecture. MovieExplorer lets you browse trending movies, search, view details, and save favorites offline — all backed by a **fake network layer** so it runs with **no API key and no internet connection**.

> **Why this repo exists:** it's a compact but realistic reference for modern iOS engineering — `@Observable` view models, async/await, the repository pattern, protocol-based dependency injection, SwiftData persistence, type-safe navigation, and Swift Testing — without being over-engineered. Each phase ships with a beginner-to-intermediate friendly write-up in [`docs/`](docs/).

---

## 📋 Project Status

MovieExplorer is built in **strict, reviewable phases**. Each phase ends with a compiling app, passing tests, a summary doc, and exactly one commit.

| Phase | Scope | Status |
|------:|-------|:------:|
| 1 | Foundation: project config, folder structure, design system base, navigation, DI root, tab shell | ✅ Done |
| 2 | Models + fake API + repository + Home (trending) | ✅ Done |
| **3** | SwiftData favorites + movie details | ✅ Done |
| 4 | Search + settings + tests + polish | ⬜ Planned |

See the phase write-ups in [`docs/`](docs/) — the latest is [`docs/PHASE_3_SUMMARY.md`](docs/PHASE_3_SUMMARY.md).

---

## ✨ Features (target scope)

- 🔥 Browse **trending movies** in a poster grid
- 🔎 **Search** movies with a debounced query
- 🎞️ Open **movie details** (overview, rating, genres)
- ❤️ Mark movies as **favorites**, stored with SwiftData
- 📴 View favorites **fully offline**
- ⚙️ **Settings**: appearance (system/light/dark) and content language
- 🔄 **Pull to refresh**, plus explicit **loading / empty / error** states everywhere

---

## 🧰 Tech Stack

| Area | Choice |
|------|--------|
| Language | Swift 6 (Swift 6 language mode, strict concurrency) |
| Min. deployment | iOS 17.0 |
| Toolchain | Xcode 16+ |
| UI | SwiftUI only |
| State / observation | Observation framework (`@Observable`, `@State`, `@Environment`) |
| Concurrency | `async/await`, `Task`, actors, `AsyncStream` |
| Persistence | SwiftData (favorites) |
| Preferences | `@AppStorage` behind a `SettingsStore` |
| Dependency injection | Protocol-based, single composition root (`AppEnvironment`) via `@Environment` |
| Networking | Protocol `MovieService` + `FakeMovieService` (bundled JSON + simulated latency) |
| Navigation | `NavigationStack` + type-safe `Route` enum |
| Testing | Swift Testing (`@Test`, `#expect`) with protocol fakes |
| Images | `AsyncImage` |

No third-party dependencies — everything uses first-party Apple frameworks.

---

## 🏛️ Architecture

MovieExplorer uses a clean, layered architecture with a strict, one-directional data flow:

```
SwiftUI View → @Observable ViewModel → UseCase → Repository → FakeMovieService / SwiftData
       ↑___________________________ state / AsyncStream ___________________________|
```

**Layers & rules**

- **Views** are mostly stateless: they render state and forward user intents to a view model.
- **View models** are `@MainActor @Observable` and expose **read-only** state (`private(set)`), plus intent methods (`load()`, `refresh()`, …).
- **Use cases** are thin, single-purpose wrappers over repositories that keep view models clean.
- **Repositories** hide data sources (fake API, SwiftData, settings) behind protocols declared in the domain layer.
- **Models are separated per layer** with mappers between them:
  - **DTO** (`Codable`) for the fake network/JSON
  - **`@Model`** entity for persisted favorites (SwiftData)
  - **Domain model** (plain `Sendable` struct) for app logic and the UI
- **Single source of truth:** the UI observes local/derived state; favorites are observed from SwiftData, never pushed from the network.
- **Type-safe navigation:** a `Route` enum drives `navigationDestination`; detail screens are pushed, never tab roots.
- **Concurrency:** UI-facing types are `@MainActor`; shared value types are `Sendable`.

Detailed architecture docs land in `docs/ARCHITECTURE.md` (Phase 4).

---

## 🗂️ Folder Structure

```
MovieExplorer/
├── App/            # @main entry point + RootView (TabView host)
├── Core/
│   ├── Common/         # AppError and shared utilities
│   ├── DesignSystem/   # Theme, color & type tokens, reusable state views
│   ├── Networking/     # MovieService protocol, FakeMovieService, DTOs, JSON  ✅
│   ├── Persistence/    # ModelContainer, FavoriteMovie @Model, FavoritesStore  ✅
│   ├── Storage/        # SettingsStore (@AppStorage-backed)                    (Phase 4)
│   └── Navigation/     # Route enum + Router
├── Domain/
│   ├── Model/          # Movie domain struct, AppTheme, ContentLanguage        (Phase 2+)
│   ├── Repository/     # MovieRepository, SettingsRepository protocols         (Phase 2+)
│   └── UseCase/        # One type per use case                                 (Phase 2+)
├── Data/
│   ├── Mapper/         # DTO↔Domain and @Model↔Domain mappers                  (Phase 2+)
│   └── Repository/     # Repository implementations                           (Phase 2+)
├── Feature/
│   ├── Home/           # HomeView + HomeViewModel + HomeState
│   ├── Search/         # SearchView + SearchViewModel + SearchState
│   ├── Favorites/      # FavoritesView + FavoritesViewModel + FavoritesState
│   ├── Details/        # MovieDetailsView + view model + state                 ✅
│   └── Settings/       # SettingsView + SettingsViewModel + SettingsState
└── DI/
    └── AppEnvironment.swift   # composition root: services → repositories → use cases
```

Folders marked with a phase are scaffolded now and populated in that phase.

---

## ▶️ How to Run

**Requirements:** macOS with Xcode 16 or newer (built and tested with Xcode 26 / Swift 6.3) and an iOS 17+ simulator.

1. Open `MovieExplorer.xcodeproj` in Xcode.
2. Select the **MovieExplorer** scheme and an iOS 17+ simulator.
3. Press **⌘R** to run.

Or from the command line:

```bash
xcodebuild -project MovieExplorer.xcodeproj -scheme MovieExplorer \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

No configuration, API keys, or network access are required — all data is bundled.

---

## 🌐 How the Fake API Works

Networking is modelled exactly like a real app so a live `URLSession` implementation can drop in later **without changing any callers**:

- A protocol (`MovieService`) defines the API surface.
- `FakeMovieService` implements it using **bundled JSON** decoded with `Codable`, and simulates latency with `Task.sleep`.
- A `shouldThrowError` flag (off by default) makes it easy to exercise error states.

_(Implemented in Phase 2 ✅ — see `Core/Networking`.)_

---

## 💾 How Local Persistence Works

Favorites are stored with **SwiftData** (the `FavoriteMovie` `@Model`). A `@ModelActor` store (`FavoritesStore`) owns the `ModelContext` off the main actor and publishes changes as an `AsyncStream`, so the UI observes favorites as the single source of truth — the Favorites screen and the hearts on Home/Details stay live, and everything works fully offline. _(Implemented in Phase 3 ✅ — see `Core/Persistence`.)_

### SwiftData → Core Data note

SwiftData is a modern, Swift-native layer built **on top of Core Data**. The mapping is direct:

| SwiftData | Core Data equivalent |
|-----------|----------------------|
| `@Model` class | `NSManagedObject` subclass / entity |
| `ModelContainer` | `NSPersistentContainer` |
| `ModelContext` | `NSManagedObjectContext` |
| `@Query` | `NSFetchRequest` + `NSFetchedResultsController` |
| `#Predicate` | `NSPredicate` |
| in-memory container (tests) | `NSPersistentStoreDescription` with `/dev/null` URL |

Because SwiftData is backed by Core Data, a migration to raw Core Data (or interop with an existing Core Data stack) is feasible without changing the domain layer — repositories hide the store behind a protocol.

---

## ✅ Testing

Unit tests use **Swift Testing** (`@Test`, `#expect`) with protocol-based fakes; the SwiftData favorites store is tested against an in-memory `ModelContainer`. Suites currently cover the trending/search use cases, `HomeViewModel`, `MovieDetailsViewModel`, and `FavoritesStore` (insert / read / remove / observe). See `docs/TESTING.md` (Phase 4).

---

## 📚 Documentation

- [`docs/PHASE_1_SUMMARY.md`](docs/PHASE_1_SUMMARY.md) — Phase 1 write-up ✅
- [`docs/PHASE_2_SUMMARY.md`](docs/PHASE_2_SUMMARY.md) — Phase 2 write-up ✅
- [`docs/PHASE_3_SUMMARY.md`](docs/PHASE_3_SUMMARY.md) — Phase 3 write-up ✅
- `docs/ARCHITECTURE.md`, `docs/TESTING.md`, `docs/LEARNING_NOTES.md`, `docs/INTERVIEW_NOTES.md`, `docs/ROADMAP.md` — added across later phases
- [`CONTRIBUTING.md`](CONTRIBUTING.md) · [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) · [`SECURITY.md`](SECURITY.md) · [`CHANGELOG.md`](CHANGELOG.md)

---

## 📸 Screenshots

_Screenshots will be added as the UI is built out (see `docs/SCREENSHOTS.md` in a later phase)._

| Home | Search | Favorites | Settings |
|------|--------|-----------|----------|
| _tbd_ | _tbd_ | _tbd_ | _tbd_ |

---

## 🗺️ Roadmap

- **Phase 2** — Trending movies via the fake service + repository + `HomeViewModel`
- **Phase 3** — SwiftData favorites and the movie details screen
- **Phase 4** — Debounced search, settings, full test suites, and CI

A detailed roadmap lands in `docs/ROADMAP.md` (Phase 4).

---

## 📄 License

Released under the [MIT License](LICENSE).
