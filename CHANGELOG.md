# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project follows
[Conventional Commits](https://www.conventionalcommits.org/).

## [Unreleased]

_Phase 2 will add the domain models, the fake API, the repository, and the Home (trending) screen._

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
