# Screenshots

Captured on an iPhone 17 Pro simulator (iOS 26). Posters are loaded via `AsyncImage` from placeholder image URLs; movie data itself is bundled, so the app works offline (posters fall back to a placeholder).

## Home — light & dark

The appearance is driven by **Settings → Appearance**, applied app-wide via `preferredColorScheme`.

| Light | Dark |
|-------|------|
| ![Home, light appearance](screenshots/home-light.png) | ![Home, dark appearance](screenshots/home-dark.png) |

## Other screens

Search (`.searchable` + debounced results), Favorites (offline list, swipe-to-delete), Details (backdrop hero + genre chips + favorite toggle), and Settings (appearance/language pickers + About) are implemented and exercised by the test suite. Additional captures can be added here as the UI evolves.
