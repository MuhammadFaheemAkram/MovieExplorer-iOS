# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project follows
[Conventional Commits](https://www.conventionalcommits.org/).

## [Unreleased]

_Phase 3 will add SwiftData-backed favorites and the movie details screen._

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
