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
| 3 | SwiftData favorites + movie details | ✅ Done |
| **4** | Search + settings + tests + polish | ✅ Done |

All four phases are complete — see the per-phase write-ups in [`docs/`](docs/).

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
| Persistence | SwiftData (favorites) · `UserDefaults` (settings) |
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
SwiftUI View → @Observable ViewModel → UseCase → Repository → FakeMovieService / SwiftData / UserDefaults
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

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for the full breakdown.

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
│   ├── Storage/        # SettingsStore (UserDefaults-backed)                  ✅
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

All layers are now populated; the tree above is the final structure.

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

### Preferences

Appearance and content-language preferences persist in **`UserDefaults`** behind a `SettingsStore` actor (views never read `UserDefaults` directly). They're exposed as an `AsyncStream<AppSettings>`; the appearance choice drives the app's `preferredColorScheme` immediately.

---

## ✅ Testing

Unit tests use **Swift Testing** (`@Test`, `#expect`) with protocol-based fakes, an in-memory SwiftData `ModelContainer`, and isolated `UserDefaults` suites. **21 tests across 8 suites** cover the use cases (trending / search / toggle-favorite), the view models (`HomeViewModel`, `SearchViewModel`, `MovieDetailsViewModel`), and the stores (`FavoritesStore`, `SettingsStore`). See [`docs/TESTING.md`](docs/TESTING.md).

---

## 📚 Documentation

- **Guides:** [`ARCHITECTURE`](docs/ARCHITECTURE.md) · [`TESTING`](docs/TESTING.md) · [`LEARNING_NOTES`](docs/LEARNING_NOTES.md) · [`INTERVIEW_NOTES`](docs/INTERVIEW_NOTES.md) · [`ROADMAP`](docs/ROADMAP.md) · [`SCREENSHOTS`](docs/SCREENSHOTS.md)
- **Phase write-ups:** [Phase 1](docs/PHASE_1_SUMMARY.md) · [Phase 2](docs/PHASE_2_SUMMARY.md) · [Phase 3](docs/PHASE_3_SUMMARY.md) · [Phase 4](docs/PHASE_4_SUMMARY.md)
- **Project:** [`CONTRIBUTING`](CONTRIBUTING.md) · [`CODE_OF_CONDUCT`](CODE_OF_CONDUCT.md) · [`SECURITY`](SECURITY.md) · [`CHANGELOG`](CHANGELOG.md)

---

## 📸 Screenshots

Home in light and dark appearance (driven by the Settings screen). More in [`docs/SCREENSHOTS.md`](docs/SCREENSHOTS.md).

| Light | Dark |
|-------|------|
| ![Home, light appearance](docs/screenshots/home-light.png) | ![Home, dark appearance](docs/screenshots/home-dark.png) |

---

## 🗺️ Roadmap

All four build phases are complete. Next steps — real TMDB networking, pagination, image caching, richer details, snapshot/UI tests, and localization — are tracked in [`docs/ROADMAP.md`](docs/ROADMAP.md).

---

## 📄 License

Released under the [MIT License](LICENSE).
