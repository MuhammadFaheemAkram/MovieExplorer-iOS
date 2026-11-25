# Phase 5 — The Real Movie Explorer API

Branch: `feature/api-binding` (`main` keeps the fake-API app of Phases 1–4).

---

## 🎯 Phase Goal

Connect MovieExplorer to the **Movie Explorer API** (`~/BitFuse/Python/movie-explorer-api`: FastAPI + PostgreSQL, port 8000), the same backend the Android app uses, and bring the iOS app to the same feature set:

- movies, search and details from the server;
- **favorites on the server**: the SwiftData store goes, as Room did on Android;
- **add, edit and delete** movies, shown only with **Settings › Manage movies** on.

The Android app's API work (its Phases 5–7) was the specification. The two apps needed the same endpoints, so no API change was needed.

---

## 🧱 What Was Implemented

| Area | What |
| --- | --- |
| Networking | <ul><li>`APIConfiguration`: base URL, overridable with `MOVIE_API_BASE_URL`</li><li>`APIClient`: a small `URLSession` wrapper</li><li>`RemoteMovieService`: one function per endpoint</li><li>DTOs: `MovieDTO` (camelCase keys, `releaseYear` as a number, `isFavorite`), `MovieListDTO`, `MovieRequestDTO`, `APIErrorDTO`</li></ul> |
| Errors | `AppError.server(message:statusCode:)` carries the API's own text: <ul><li>404 / 409: the server's sentence</li><li>422: FastAPI's list → "title: String should have at least 1 character"</li><li>no connection → `.network` ("Could not reach the Movie Explorer server…")</li></ul> |
| Favorites | On the server (`GET /favorites`, `PUT` / `DELETE /favorites/{id}`). `FavoritesStore`, `FavoriteMovie` and `PersistenceController` (SwiftData) were removed |
| Screen sync | `Broadcast<Value>`, a tiny Kotlin `MutableStateFlow` built as an actor. The repository keeps two: <ul><li>**favorites**: a toggle anywhere updates every heart</li><li>**catalog changes**: Home, Search and Details reload after an add / edit / delete</li></ul> |
| Add / Edit | <ul><li>`MovieFormView` sheet + `MovieFormViewModel` (one for both modes)</li><li>`MovieFormValidator`: a port of the Android validator, with the API's rules</li><li>Empty image links get a picsum placeholder</li><li>Edit loads the current values from the server</li></ul> |
| Delete | Details › ••• › Delete, with a confirmation; on success the screen closes |
| Settings | "Manage movies" toggle (UserDefaults, off by default). Only hides the buttons: the API has no login. "Server" row in About |
| Networking rules | `Config/MovieExplorer-Info.plist` (merged into the generated Info.plist): `NSAllowsLocalNetworking` |
| Search | Server-side: matches titles AND genres ("thriller" finds 4 movies, none with the word in the title) |
| Tests | 21 → **49** (12 suites): validator, form view model, details delete, favorites states, repository against a fake server, API client against **recorded API responses** |

---

## 🍏 iOS / Swift Concepts Demonstrated

| Concept | Where |
| --- | --- |
| `URLSession` async/await | `APIClient.perform`: `try await session.data(for:)` |
| Mapping transport errors to domain errors | `URLError` → `.network`, status codes → `.server`, `DecodingError` → `.decoding`; cancellation passed through |
| `Codable` with custom keys | `CodingKeys` (`posterURL` ↔ `posterUrl`); a custom `init(from:)` for `detail` being a String OR a list |
| `async let` (parallel requests) | `trendingMovies()` loads the movies and the favorites at the same time |
| Actors as shared state | `Broadcast` (like `StateFlow`); `FakeMovieService` in tests |
| `AsyncStream` forwarding | The repository turns an actor's async `stream()` into a stream returned synchronously |
| `@Observable` + `@Bindable` forms | The text fields bind to `viewModel.form` directly: every keystroke is kept |
| `URLProtocol` stubbing | `StubURLProtocol` answers a test `URLSession` with recorded JSON |
| App Transport Security | `NSAllowsLocalNetworking` instead of a global `NSAllowsArbitraryLoads` |
| Info.plist with synchronized folders | Keep a partial plist OUTSIDE the synchronized group, or it is also copied as a resource |

---

## 🔁 Data Flow

```text
Details › Delete › confirm
  MovieDetailsViewModel.delete()
    DeleteMovieUseCase → MovieRepositoryImpl.deleteMovie(id:)
      RemoteMovieService.deleteMovie → APIClient: DELETE /api/v1/movies/25 → 204
      favorites.update { remove 25 }          (the server's ON DELETE CASCADE, mirrored)
      catalogChanges.update { +1 }
  state = .deleted → the view calls dismiss()
  HomeViewModel (observing catalogChanges) → GET /movies again → the movie is gone
```

---

## 📏 Measured / Verified in the Simulator (iPhone 17 Pro, iOS 26.5)

The server log of the whole session, in order:

```text
POST   /movies          409   duplicate "Aurora Protocol" 2026: the API's sentence shown in the form
POST   /movies          201   "IOS Tes" created → the app opened its details
PATCH  /movies/25       200   renamed "Swift Test Movie", genres "Drama, drama, Test" → ["Drama","Test"]
PUT    /favorites/25    200   → listed in the Favorites tab
DELETE /movies/25       204   → back to Home; GET /favorites → 0 (the cascade)
```

(Two 422s and one 409 just before these came from recording the test fixtures with curl.)

- **Empty form → Save:** 4 field errors and **no request**. Typing in a field clears its error.
- **Search "thriller":** 4 results, matched by genre on the server.
- **API stopped:**
  - Home: "Could not reach the Movie Explorer server. Make sure the backend is running and try again." with a Try Again button.
  - After restarting the API, Try Again loaded the grid.
- **Plain http to 127.0.0.1** worked even without an ATS exception. The exception is for an iPhone using the Mac's 192.168.x.x address, which was **not tested on a device**.
- 16 movies before and after; the user's own "Test Movie" (id 22) was never touched.

---

## 🐞 Problems Found and Fixed

1. **A race on the Favorites screen.**
   - **What happened:** with the server stopped, the failed refresh set an error, and then the already known (cached) list arrived and replaced it. Which one you saw depended on timing.
   - **Rule now:** the error screen appears only while nothing is known (`.loading`). A list already shown stays (the last known favorites beat an error screen), and a failed pull-to-refresh shows an alert.
   - Two tests cover it.
2. **The title "IOS Tes".** In the first add, my Save tap reached the app while the simulator was still typing, so the end of the title was cut.
   - Retested in Edit with a pause: all 16 characters of "Swift Test Movie" arrived. So it wasn't the form, which binds `@Observable` state synchronously.
   - The capital "I" came from sentence autocapitalization on the title field.
3. **The simulator other sessions use.** "iPhone 17 Pro Max" was in use by another Claude session, so this phase used "iPhone 17 Pro".
4. **Known, not fixed: posters sometimes stay as the film icon.**
   - picsum.photos answers in 1.1–1.5 s, and `AsyncImage` shows its failure placeholder for good when a load fails or is interrupted.
   - The design-system `PosterImage` has no retry. It already behaved this way on `main`, so it's listed in the roadmap rather than changed here.

---

## 📁 Important Files Added / Changed

| File | What |
| --- | --- |
| `Core/Networking/APIConfiguration.swift` | Base URL and its override |
| `Core/Networking/APIClient.swift` | Requests, status checks, error mapping |
| `Core/Networking/RemoteMovieService.swift` | The 8 endpoints |
| `Core/Networking/MovieDTO.swift` | The API's JSON, incl. the two shapes of `detail` |
| `Core/Common/Broadcast.swift` | Shared observable value (actor) |
| `Data/Repository/MovieRepositoryImpl.swift` | Server first, then the broadcasts |
| `Feature/MovieForm/*` | Validator, view model, sheet |
| `Feature/Details/*` | Edit / Delete menu, `.deleted` state |
| `Config/MovieExplorer-Info.plist` | `NSAllowsLocalNetworking` |
| `MovieExplorerTests/Fixtures/*.json` | Recorded API responses |
| Removed | `FakeMovieService`, `trending_movies.json`, `FavoritesStore`, `FavoriteMovie`, `PersistenceController`, `FavoriteMovieMapper`, `FavoritesStoreTests` |

---

## 🎤 Interview Notes

- **"How do you structure networking in a SwiftUI app?"**
  - A protocol per API (`MovieService`) and a thin client that owns `URLSession` and error mapping.
  - DTOs separate from domain models; mapping in the data layer; view models see domain types and `AppError` only.
- **"How do several screens stay in sync without a database?"**
  - A shared observable value in the repository (here an actor with `AsyncStream`s: the same idea as Kotlin's `StateFlow`).
  - Writes go to the server first; only on success is the shared value changed.
- **"How do you test networking without a server?"**
  - A `URLProtocol` stub for the transport.
  - Responses recorded from the real server as fixtures (contract tests).
  - An in-memory fake service for the layers above.
- **"ATS and local servers?"** `NSAllowsLocalNetworking` allows http to local addresses only; `NSAllowsArbitraryLoads` would allow it everywhere (and draws App Review questions).
- **"Why is the Manage switch not security?"** It only hides buttons; anyone can call the API. Real protection is server-side (an API key, or login + roles, as SpendWise and Evently do).

---

## 📝 Learning Checklist

- [ ] I can explain how `APIClient` turns a 422 list into one readable message
- [ ] I can explain why favorites moved from SwiftData to the server
- [ ] I can explain `Broadcast` and compare it with `StateFlow`
- [ ] I know why the Edit form loads from the server instead of reusing the Details copy
- [ ] I can explain the Favorites race and the rule that fixed it
- [ ] I can add a new recorded fixture and a test for it

---

## 🚀 Future Improvements

- Paging with `offset` / `total` (the API supports it; the app loads one page of 50, as Android does).
- An offline cache (e.g. SwiftData as a cache of server data, like Room in the SpendWise / Evently Android apps).
- Retry poster images that failed to load.
- A UI test for add → edit → delete.
- Login on the API, so "Manage movies" becomes real permission instead of a switch.
