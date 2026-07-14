# Contributing to MovieExplorer

Thanks for your interest! MovieExplorer is a learning-focused reference project, so contributions that improve clarity, correctness, or teaching value are especially welcome.

## Ground Rules

- Be respectful — see the [Code of Conduct](CODE_OF_CONDUCT.md).
- Keep the architecture intact: respect the layer boundaries (View → ViewModel → UseCase → Repository → data source) and the "SwiftUI only" convention.
- Prefer first-party Apple frameworks; avoid adding third-party dependencies.

## Development Setup

- macOS with **Xcode 16+** (developed with Xcode 26 / Swift 6.3).
- Open `MovieExplorer.xcodeproj`, select the `MovieExplorer` scheme, and run on an iOS 17+ simulator.

## Coding Conventions

- **Swift 6** language mode; keep the build free of warnings.
- UI-facing types are `@MainActor`; shared value types are `Sendable`.
- View models are `@Observable` and expose **read-only** state with intent methods.
- Add comments to explain *architecture decisions*, not to narrate obvious code.
- Match the existing file layout and naming.

## Commits

This project uses **[Conventional Commits](https://www.conventionalcommits.org/)**:

```
<type>(<scope>): <message>
```

Examples: `feat(home): implement trending grid`, `test(search): add debounce tests`, `docs(project): update architecture notes`.

## Pull Requests

1. Fork and create a topic branch.
2. Ensure the app **compiles** and all **tests pass** (`⌘U` or `xcodebuild test`).
3. Update or add documentation where relevant.
4. Open a PR with a clear description of the change and its motivation.

## Tests

Use **Swift Testing** (`@Test`, `#expect`, `#require`) with protocol-based fakes. SwiftData is tested with an in-memory `ModelContainer`.
