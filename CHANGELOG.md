# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project follows
[Conventional Commits](https://www.conventionalcommits.org/).

## [Unreleased]

_All four build phases are complete. See [`docs/ROADMAP.md`](docs/ROADMAP.md) for what's next._

## [0.4.0] — 2026-07-15 — Phase 4: Search + Settings + Tests + Polish

### Added
- Search feature: `SearchState`, `SearchViewModel` (Combine `debounce` + `removeDuplicates`), and `SearchView` with `.searchable` covering idle / loading / results / no-results / error.
- Settings domain (`AppTheme`, `ContentLanguage`, `AppSettings`) and persistence: `SettingsStore` (a `UserDefaults`-backed actor) + `SettingsRepositoryImpl`.
- `ObserveSettingsUseCase`, `UpdateThemeUseCase`, `UpdateLanguageUseCase`.
- Settings screen: appearance picker (drives `preferredColorScheme` app-wide via a `RootView` observation), content-language picker, and an About section.
- `MovieRow`/`GenreChip` reuse across search and details; `AppTheme` → `ColorScheme` mapping.
- Tests: `SettingsStore`, `SearchViewModel`, and `ToggleFavoriteUseCase` — 21 tests across 8 suites total.
- Finalized documentation (`ARCHITECTURE`, `TESTING`, `LEARNING_NOTES`, `INTERVIEW_NOTES`, `ROADMAP`, `SCREENSHOTS` + light/dark screenshots), GitHub issue/PR templates, and a GitHub Actions `ios-ci.yml` (build + test on a simulator).

### Changed
- Home and Favorites re-subscribe to the favorites stream on each appear, so returning to a tab always shows current state.
- Removed the last folder placeholder and its build-file exception; the project file is back to a clean synchronized-folder setup.

## [0.3.0] — 2026-07-15 — Phase 3: SwiftData Favorites + Details

### Added
- `FavoriteMovie` SwiftData `@Model` and a `PersistenceController` `ModelContainer` factory (with an in-memory option for tests).
- `FavoritesStore`, a `@ModelActor` that owns its `ModelContext` off the main actor and streams favorite changes via `AsyncStream` — the single source of truth for favorites.
- `@Model` ↔ domain mappers (`FavoriteMovieMapper`).
- `ObserveFavoritesUseCase` and `ToggleFavoriteUseCase`; favorites wired through `MovieRepositoryImpl` and `AppEnvironment`.
- Favorites feature: `FavoritesState`, `FavoritesViewModel`, and an offline `FavoritesView` with swipe-to-delete.
- Details feature: `MovieDetailsState`, `MovieDetailsViewModel`, and `MovieDetailsView` (backdrop hero, rating, genres, overview, persisted favorite toggle), reached via `Route.movieDetails(id:)`.
- Favorite hearts on Home cards now reflect the store live via observation.
- Design-system components: `MovieRow` and `GenreChip`.
- `FavoritesStoreTests` (in-memory container: insert / read / remove / observe) and `MovieDetailsViewModelTests`; `HomeViewModelTests` updated for the observed-favorites wiring.

## [0.2.0] — 2026-07-15 — Phase 2: Models + Fake API + Repository + Home

### Added
- Domain `Movie` model, `Codable` `MovieDTO` (+ `CodingKeys`), and a DTO→domain mapper.
- `MovieService` protocol with `FakeMovieService` backed by bundled `trending_movies.json`, simulated latency, and a `shouldThrowError` toggle.
- `MovieRepository` protocol and `MovieRepositoryImpl` (network portion; favorites stubbed until Phase 3).
- `GetTrendingMoviesUseCase`, `SearchMoviesUseCase`, and `GetMovieDetailsUseCase`, wired through `AppEnvironment`.
- Home feature: `HomeState`, `HomeViewModel` (`@MainActor @Observable`), and a `LazyVGrid` `HomeView` with loading/empty/error states and pull-to-refresh.
- Design-system components: `PosterImage`, `RatingBadge`, `FavoriteButton`, `MovieCard`.
- `MovieExplorerTests` unit-test target (Swift Testing) covering the trending/search use cases and `HomeViewModel`, plus a shared scheme so the suite runs from the command line and CI.

## [0.1.0] — 2026-07-15 — Phase 1: Foundation

### Added
- Swift 6 language-mode configuration (strict concurrency; iOS 17 deployment target).
- Full layered folder structure (`App`, `Core`, `Domain`, `Data`, `Feature`, `DI`).
- Design system base: `Theme`, color and typography tokens, and `LoadingView` / `ErrorView` / `EmptyStateView`.
- Shared `AppError` type in `Core/Common`.
- Type-safe navigation: `Route` enum and `@Observable` `Router`.
- `AppEnvironment` composition root, injected via the SwiftUI environment.
- `RootView` tab shell (Home, Search, Favorites, Settings), each in its own `NavigationStack`.
- Initial `README.md` and `docs/PHASE_1_SUMMARY.md`, plus standard repository files.
