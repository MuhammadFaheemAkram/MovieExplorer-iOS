# 🎬 MovieExplorer

A learning-focused, production-inspired iOS app built with **SwiftUI**, **Swift 6**, and a clean, layered architecture. MovieExplorer lets you browse trending movies, search, view details, save favorites, and add, edit or delete movies.

> **Branch `feature/api-binding`:** the app talks to the real **Movie Explorer API** (FastAPI + PostgreSQL, `~/BitFuse/Python/movie-explorer-api`), like the Android app. `main` keeps the original fake-API version (bundled JSON, SwiftData favorites). See [Phase 5](docs/PHASE_5_SUMMARY.md).

> **Why this repo exists:** it's a compact but realistic reference for modern iOS engineering — `@Observable` view models, async/await, the repository pattern, protocol-based dependency injection, SwiftData persistence, type-safe navigation, and Swift Testing — without being over-engineered. Each phase ships with a beginner-to-intermediate friendly write-up in [`docs/`](docs/).

---

## 📋 Project Status

MovieExplorer is built in **strict, reviewable phases**. Each phase ends with a compiling app, passing tests, a summary doc, and exactly one commit.

| Phase | Scope | Status |
|------:|-------|:------:|
| 1 | Foundation: project config, folder structure, design system base, navigation, DI root, tab shell | ✅ Done |
| 2 | Models + fake API + repository + Home (trending) | ✅ Done |
| 3 | SwiftData favorites + movie details | ✅ Done |
| 4 | Search + settings + tests + polish | ✅ Done |
| **5** | The real Movie Explorer API (`URLSession`), server-side favorites, add / edit / delete movies | ✅ Done (review) |

See the per-phase write-ups in [`docs/`](docs/).

---

## ✨ Features (target scope)

- 🔥 Browse **trending movies** in a poster grid
- 🔎 **Search** movies by title or genre (on the server) with a debounced query
- 🎞️ Open **movie details** (overview, rating, genres)
- ❤️ Mark movies as **favorites**, saved on the server
- ➕ **Add, edit and delete** movies (Settings › Manage movies), with the same validation rules as the API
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
| Persistence | The Movie Explorer API (movies, favorites) · `UserDefaults` (settings) |
| Preferences | `@AppStorage` behind a `SettingsStore` |
| Dependency injection | Protocol-based, single composition root (`AppEnvironment`) via `@Environment` |
| Networking | Protocol `MovieService` + `RemoteMovieService` over a small `URLSession` client (`APIClient`) |
| Navigation | `NavigationStack` + type-safe `Route` enum |
| Testing | Swift Testing (`@Test`, `#expect`) with protocol fakes |
| Images | `AsyncImage` |

No third-party dependencies — everything uses first-party Apple frameworks.

---

## 🏛️ Architecture

MovieExplorer uses a clean, layered architecture with a strict, one-directional data flow:

```
SwiftUI View → @Observable ViewModel → UseCase → Repository → RemoteMovieService (URLSession) / UserDefaults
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
│   ├── Common/         # AppError, Broadcast (a tiny StateFlow)
│   ├── DesignSystem/   # Theme, color & type tokens, reusable state views
│   ├── Networking/     # APIConfiguration, APIClient, MovieService, RemoteMovieService, DTOs
│   ├── Storage/        # SettingsStore (UserDefaults-backed)                  ✅
│   └── Navigation/     # Route enum + Router
├── Domain/
│   ├── Model/          # Movie domain struct, AppTheme, ContentLanguage        (Phase 2+)
│   ├── Repository/     # MovieRepository, SettingsRepository protocols         (Phase 2+)
│   └── UseCase/        # One type per use case                                 (Phase 2+)
├── Data/
│   ├── Mapper/         # DTO↔Domain and Draft→request mappers
│   └── Repository/     # Repository implementations                           (Phase 2+)
├── Feature/
│   ├── Home/           # HomeView + HomeViewModel + HomeState
│   ├── Search/         # SearchView + SearchViewModel + SearchState
│   ├── Favorites/      # FavoritesView + FavoritesViewModel + FavoritesState
│   ├── Details/        # MovieDetailsView + view model + state (Edit / Delete menu)
│   ├── MovieForm/      # Add / Edit sheet, view model, validator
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

The app needs the **Movie Explorer API** running on the Mac (port 8000):

```bash
cd ~/BitFuse/Python/movie-explorer-api && source .venv/bin/activate && uvicorn app.main:app --port 8000
```

The Simulator reaches it at `http://127.0.0.1:8000/api/v1/` (the default). For an iPhone on the same Wi-Fi, set `MOVIE_API_BASE_URL` (e.g. `http://192.168.1.20:8000/api/v1/`) in the scheme's environment variables and start the API with `--host 0.0.0.0`. Plain `http` is allowed only for local addresses (`NSAllowsLocalNetworking` in `Config/MovieExplorer-Info.plist`).

To add, edit or delete movies, turn on **Settings › Manage movies**.

---

## 🌐 How the API Works

- `MovieService` (protocol) lists the endpoints; `RemoteMovieService` calls them through `APIClient`, a small `URLSession` wrapper.
- `APIClient` turns every failure into an `AppError`: no connection → `.network`, 4xx/5xx → `.server(message:)` with the API's own `"detail"` text (409 duplicates, 422 field errors as "rating: Input should be…"), bad JSON → `.decoding`.
- `MovieRepositoryImpl` keeps two in-memory broadcasts (favorites, "catalog changed") so every screen updates after a toggle, add, edit or delete — the same design as the Android app.

_(Phase 5 — see `Core/Networking` and [`docs/PHASE_5_SUMMARY.md`](docs/PHASE_5_SUMMARY.md). The fake JSON service of Phase 2 is gone.)_

---

## 💾 Local Persistence

Movies and favorites live on the **server** now (the SwiftData favorites store of Phase 3 was removed, as the Android app removed Room). The only local data is the settings below. The SwiftData notes stay for reference.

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

Appearance, content-language and "Manage movies" preferences persist in **`UserDefaults`** behind a `SettingsStore` actor (views never read `UserDefaults` directly). They're exposed as an `AsyncStream<AppSettings>`; the appearance choice drives the app's `preferredColorScheme` immediately.

---

## ✅ Testing

Unit tests use **Swift Testing** (`@Test`, `#expect`) with protocol-based fakes, an in-memory fake server (`FakeMovieService`), a `URLProtocol` stub, and isolated `UserDefaults` suites. **49 tests across 12 suites** cover the use cases, the view models (Home, Search, Details incl. delete, Favorites, the movie form), the validator, the repository, and the API client against **JSON recorded from the real API** (`MovieExplorerTests/Fixtures`). No test needs the server running. See [`docs/TESTING.md`](docs/TESTING.md).

---

## 📚 Documentation

- **Guides:** [`ARCHITECTURE`](docs/ARCHITECTURE.md) · [`TESTING`](docs/TESTING.md) · [`LEARNING_NOTES`](docs/LEARNING_NOTES.md) · [`INTERVIEW_NOTES`](docs/INTERVIEW_NOTES.md) · [`ROADMAP`](docs/ROADMAP.md) · [`SCREENSHOTS`](docs/SCREENSHOTS.md)
- **Phase write-ups:** [Phase 1](docs/PHASE_1_SUMMARY.md) · [Phase 2](docs/PHASE_2_SUMMARY.md) · [Phase 3](docs/PHASE_3_SUMMARY.md) · [Phase 4](docs/PHASE_4_SUMMARY.md) · [Phase 5](docs/PHASE_5_SUMMARY.md)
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
