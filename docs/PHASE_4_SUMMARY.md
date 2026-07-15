# Phase 4 — Search + Settings + Tests + Polish

> Beginner-to-intermediate friendly write-up of the final phase.

---

## 🎯 Phase Goal

Phase 4 completes the app: the two remaining screens (**Search** and **Settings**), the rest of the **test suites**, some **polish**, and the finalized **documentation + CI**. After this phase MovieExplorer feels like a complete mid-level learning project.

The two new screens each demonstrate a distinct technique:
- **Search** introduces a **debounced** reactive query (the project's single, deliberate use of Combine).
- **Settings** introduces **`@AppStorage`/`UserDefaults` persistence behind a store**, and drives the whole app's appearance.

---

## 🧱 What Was Implemented

- **Settings domain** — `AppTheme`, `ContentLanguage`, and `AppSettings` (plain, `Sendable` domain types).
- **Settings persistence** — `SettingsStore` (a `UserDefaults`-backed `actor`) and `SettingsRepositoryImpl`; wired through `ObserveSettingsUseCase`, `UpdateThemeUseCase`, `UpdateLanguageUseCase`.
- **Search feature** — `SearchState`, `SearchViewModel` (Combine `debounce` 300 ms + `removeDuplicates`), and `SearchView` with `.searchable`, covering idle / loading / results / no-results / error.
- **Settings feature** — `SettingsViewModel` and `SettingsView` (segmented appearance picker, language picker, About section). The appearance choice drives `preferredColorScheme` app-wide via a `RootView` observation.
- **Polish** — Home and Favorites now **re-subscribe** to the favorites stream on every appear, so returning to a tab always shows current state (fixing a stale-observation edge case).
- **Tests** — `SettingsStore` (persist + emit + across-instances), `SearchViewModel` (debounce → results/no-results/idle), and `ToggleFavoriteUseCase` (end-to-end add/remove). Total: **21 tests across 8 suites**.
- **Docs & CI** — finalized `ARCHITECTURE.md`, `TESTING.md`, `LEARNING_NOTES.md`, `INTERVIEW_NOTES.md`, `ROADMAP.md`, `SCREENSHOTS.md`, the GitHub issue/PR templates, and `ios-ci.yml`.

---

## 🍏 iOS / Swift Concepts Demonstrated

- **Combine `debounce`** — the idiomatic way to throttle a fast-changing input; bridged into `async/await` for the actual request.
- **`.searchable`** — system search UI integrated with a `NavigationStack`.
- **`@AppStorage`/`UserDefaults` behind a store** — preferences persisted without views ever touching `UserDefaults` directly.
- **`preferredColorScheme`** driven by observed settings — a global effect from local state.
- **`actor` for a settings store** — safe observer/continuation management.
- **SwiftUI `Form` + `Picker`** — native settings UI with segmented and menu pickers.
- **Deterministic vs. time-based tests** — using an in-memory store and injectable debounce intervals to keep async tests reliable.

---

## 🔁 Data Flow

Search (debounced):

```
Keystroke ─▶ .searchable binding ─▶ SearchViewModel.queryChanged
      ─▶ PassthroughSubject ──debounce(300ms)──▶ SearchMoviesUseCase
      ─▶ Repository ─▶ FakeMovieService ─▶ SearchState (results / noResults / error)
```

Settings → appearance:

```
Picker ─▶ SettingsViewModel.selectTheme ─▶ UpdateThemeUseCase ─▶ SettingsRepository
      ─▶ SettingsStore (UserDefaults) ──AsyncStream──▶ RootView ─▶ .preferredColorScheme
```

---

## 📁 Important Files Added

| File | Purpose |
|------|---------|
| `Domain/Model/AppTheme.swift` · `ContentLanguage.swift` · `AppSettings.swift` | Settings domain types. |
| `Core/Storage/SettingsStore.swift` | `UserDefaults` `actor`; streams settings. |
| `Domain/Repository/SettingsRepository.swift` · `Data/Repository/SettingsRepositoryImpl.swift` | Settings repository contract + impl. |
| `Domain/UseCase/ObserveSettingsUseCase.swift` · `UpdateThemeUseCase.swift` · `UpdateLanguageUseCase.swift` | Settings intents. |
| `Feature/Search/SearchState.swift` · `SearchViewModel.swift` · `SearchView.swift` | Debounced search screen. |
| `Feature/Settings/SettingsViewModel.swift` · `SettingsView.swift` · `AppTheme+ColorScheme.swift` | Settings screen + appearance mapping. |
| `MovieExplorerTests/SettingsStoreTests.swift` · `SearchViewModelTests.swift` · `ToggleFavoriteUseCaseTests.swift` | New suites. |
| `.github/*`, `docs/*` | Templates, CI, and finalized documentation. |

---

## 🧩 Important Types Added

| Type | Kind | Responsibility |
|------|------|----------------|
| `AppTheme` / `ContentLanguage` / `AppSettings` | domain value types | Preferences |
| `SettingsStore` | `actor` | `UserDefaults` persistence + change stream |
| `SettingsRepository(Impl)` | protocol + class | Hide the store behind the domain |
| `ObserveSettings` / `UpdateTheme` / `UpdateLanguage` UseCase | `Sendable` structs | Settings intents |
| `SearchViewModel` / `SettingsViewModel` | `@MainActor @Observable` | Screen state + intents |
| `SearchState` | enum | Search UI states |

---

## 🌱 Folder Structure Changes

`Core/Storage/`, `Feature/Search/`, and `Feature/Settings/` are now populated; the last placeholder and its build-file exception were removed, so the project file is back to a clean synchronized-folder setup.

---

## 🎤 Interview Notes

**Q: Why Combine for search but async/await everywhere else?**
A: Debounce is a *continuous, time-based stream* problem, which Combine's `debounce` operator expresses cleanly. One-shot loads are simpler with `async/await`. This mirrors the project's rule: Combine only for reactive streams.

**Q: How does a settings change repaint the whole app?**
A: The appearance is stored in `UserDefaults` via `SettingsStore`, streamed as `AppSettings`, observed by `RootView`, and applied with `.preferredColorScheme`. Because it's the single source of truth, the change is global and immediate.

**Q: Why wrap `UserDefaults` instead of using `@AppStorage` in the view?**
A: `@AppStorage` couples views to storage keys and to `UserDefaults` directly. A store keeps keys in one place, makes settings observable through the same repository pattern as everything else, and keeps views testable.

**Q: How do you keep an async debounce test from being flaky?**
A: Inject the debounce interval (tiny in tests) and assert after a generous wait; keep the store in-memory. Deterministic pieces (empty-query → idle) are asserted synchronously.

---

## 📝 Learning Checklist

- ✅ Debounce input with Combine and bridge to async/await
- ✅ Integrate `.searchable` with a `NavigationStack`
- ✅ Persist preferences behind a store (no `UserDefaults` in views)
- ✅ Drive `preferredColorScheme` from observed state
- ✅ Build native settings UI with `Form`/`Picker`
- ✅ Write reliable async tests (in-memory + injectable timing)
- ✅ Set up GitHub Actions CI for an iOS app

---

## 🚀 Future Improvements

See [`ROADMAP.md`](ROADMAP.md) — real TMDB networking, pagination, richer detail data, snapshot/UI tests, localization, and widgets are natural next steps.
