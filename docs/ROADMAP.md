# Roadmap

MovieExplorer's four build phases are complete. This lists sensible next steps, grouped by theme. Nothing here is required for the app to be a complete learning project — these are directions for going further.

## Networking

- ~~Replace `FakeMovieService` with a real `URLSession`-based client~~ ✅ Phase 5: the Movie Explorer API (our own FastAPI backend). Next: paging with `offset` / `total`, an offline cache, and retrying poster images that failed to load.
- Add pagination / infinite scroll to trending and search.
- Image caching for posters/backdrops (a small `URLCache` or a lightweight cache layer behind `PosterImage`).
- Request cancellation and retry/backoff policies.

## Features

- Richer details: cast, runtime, similar movies, trailers.
- Sort/filter favorites; collections or watchlists.
- Empty/onboarding polish and haptics on favorite toggle.
- iPad layout refinements and multi-column details.

## Persistence & sync

- Migrate favorites to include user notes/ratings; demonstrate a SwiftData schema migration.
- Optional iCloud sync via SwiftData's CloudKit integration.

## Quality

- Snapshot tests for the design-system components.
- UI tests for the primary flows (search → details → favorite → offline).
- A `FavoritesViewModel` observation test.
- SwiftLint + formatting in CI.

## Platform

- Real localization for `ContentLanguage` (string catalogs) instead of a persisted label.
- A home-screen Widget showing favorites.
- App Intents / Shortcuts for "search movie".

## Tooling

- Fastlane lanes for build/test/screenshots.
- Release automation and changelog generation.
