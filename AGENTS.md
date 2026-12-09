# Home SDUI · iOS

Portfolio project: the home screen of a digital bank built with Server Driven UI. The server sends JSON
(`Server/home.json`) saying which blocks appear and in what order; the app renders them natively in SwiftUI.

## Commands

- **The maintainer has no Mac.** Nothing builds or runs locally: no Xcode, no simulator, no `swift test`.
- **CI is the only place that builds and tests** (`.github/workflows/ci.yml`, `macos-15`): `swift test` in
  `HomeSDUIKit`, then XcodeGen + `xcodebuild test` (unit + UI tests) and a screenshot of the home.
- To verify a change: push a branch and read the CI result (`gh run watch`, `gh run view --log-failed`).
- On a Mac: `brew install xcodegen && xcodegen generate`, then open `HomeSDUI.xcodeproj`.

## Language and style

- Code, comments, commits and PRs in English. README in Portuguese, with an English summary.
- Swift 5.9, iOS 16+, SwiftUI + Combine + async/await. The Xcode project is generated: edit `project.yml`, never the `.xcodeproj`.

## Workflow (agent-skills)

- Specs in `spec/` (`spec/SPEC.md`, `spec/SPEC-NNN-<slug>.md`), tasks in `tasks/`. Never in the repository root.
- `/build`: write the failing test and the code together, then **push the branch so CI runs the tests** —
  CI replaces the local red/green step. Read the failing log before changing anything else.

## Principles

### I. Architecture

- MVVM-C with Clean Architecture layers inside the `HomeSDUIKit` Swift package (Presentation, Navigation,
  Domain, Data, Models). Views never decide navigation: the view model forwards the deeplink and `AppCoordinator` decides.
- Dependencies behind protocols (`HomeServicing`, `HomeCaching`, `RemoteConfigProviding`), replaced by test doubles.

Rationale: navigation and data rules stay testable without UI.

### II. The server can evolve without breaking old apps

- Unknown component types MUST be ignored, never crash.
- Invalid JSON MUST never overwrite a good cache.

Rationale: SDUI exists so the home changes without an App Store release; old versions must survive new payloads.

### III. Tests

- Given / When / Then (BDD) naming. Unit tests (XCTest) for decoding, cache fallback, Remote Config, view model
  and coordinator; UI tests (XCUITest) only for user paths.
- Accessibility labels and identifiers on every interactive element (UI tests use them).

## Boundaries

- **Always:** keep `README.md` and `docs/home.png` in sync with what the home shows.
- **Ask first:** new dependencies (the project has none), raising the iOS deployment target.
- **Never:** edit the generated `.xcodeproj`; promise a local build or simulator run.
