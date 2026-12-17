# Swift & SwiftUI coding rules

Baseline: Swift 6 language mode, Xcode 26+, SwiftUI-first. Deployment target is the app's choice — check it before using newer APIs and guard with `if #available` / `@available`.

## Architecture

- Keep views small and declarative. Extract subviews when a `body` grows beyond ~50 lines or has repeated parts.
- State ownership:
  - `@State` — local, view-owned value state (and the owning reference to an `@Observable` model).
  - `@Binding` — child edits parent's state.
  - `@Observable` class (Observation framework, iOS 17+) for shared models; pass it via init or `.environment(model)` and read with `@Environment(Model.self)`. Prefer this over `ObservableObject`/`@Published`/`@StateObject` in new code.
  - `@Environment` for system values (`dismiss`, `colorScheme`, `dynamicTypeSize`, `openURL`).
- Keep side effects (networking, persistence) out of views: put them in models/services, call them from `.task {}` or button actions.
- Use `NavigationStack(path:)` with value-based `navigationDestination(for:)` for programmatic navigation and deep links.
- Dependency injection via initializers or environment — no global singletons for things you need to test.

## Concurrency

- Use async/await and structured concurrency. Start view work with `.task { }` (auto-cancelled when the view disappears) and `.task(id:)` to restart on change.
- UI state lives on the main actor: mark view models `@MainActor`. Heavy work off the main actor (actors, `nonisolated` async functions, `Task.detached` only when necessary).
- Fix Swift 6 data-race warnings properly (Sendable types, actors) — don't silence them with `@unchecked Sendable` or `nonisolated(unsafe)` unless you can justify it in a comment.
- Always handle cancellation and errors; show error state in UI.

## Data & networking

- `URLSession` with async/await, `Codable` models, decode with a configured `JSONDecoder` (date strategy, key strategy).
- Persistence: **SwiftData** for app data (iOS 17+), Core Data in older codebases, Keychain for secrets, UserDefaults/`@AppStorage` only for small preferences.
- Model loading state explicitly:

```swift
enum LoadState<Value> {
    case idle, loading
    case loaded(Value)
    case failed(Error)
}
```

## UI code conventions

- Use system components and semantic styling: `.font(.headline)`, `.foregroundStyle(.secondary)`, `.tint(...)`, `Color(.systemBackground)`. No hard-coded point sizes for text, no hard-coded black/white.
- Prefer `Label`, `Button(role:)`, `LabeledContent`, `ContentUnavailableView` (empty/error states), `.confirmationDialog`, `.alert`, `.sheet`, `.toolbar`, `.searchable`, `.refreshable`, `.swipeActions`.
- Use SF Symbols via `Image(systemName:)`; add `.accessibilityLabel` to icon-only buttons.
- Avoid `GeometryReader` unless you truly need sizes; prefer stacks, `Grid`, `ViewThatFits`, `containerRelativeFrame`, `Layout`.
- Lists: give items stable `Identifiable` IDs; never use array indices as identity for mutable data.
- Animations: `withAnimation` / `.animation(_, value:)` tied to a value; respect Reduce Motion.
- Liquid Glass: let standard bars/controls adopt it; for custom floating controls use `.glassEffect()` and group them in `GlassEffectContainer`. Never on content rows.

## Localisation

- All user-facing text in **String Catalogs** (`Localizable.xcstrings`). SwiftUI `Text("key")` is localised automatically; use `String(localized:)` elsewhere.
- Use formatters, never string concatenation, for dates, numbers, currency, measurements (`.formatted()`, `Date.FormatStyle`). Swedish uses comma decimals and `kr`.
- Plurals via the catalog's plural variants. Test with pseudo-languages and right-to-left.

## Quality

- **Previews** for every view, including states: empty, loading, error, long text, Dark Mode, large Dynamic Type.
- Tests: **Swift Testing** (`@Test`, `#expect`) for logic, XCTest/XCUITest for UI flows, `performAccessibilityAudit()` in UI tests.
- No force unwraps (`!`) or `try!` in production paths; handle the failure.
- Use `Logger` (OSLog) with privacy levels instead of `print`; never log personal data.
- Keep warnings at zero; enable strict concurrency checking.
- Profile with Instruments (Time Profiler, SwiftUI instrument, Allocations) when something feels slow; avoid heavy work in `body`.

## Review checklist for generated code

1. Compiles in Swift 6 mode without concurrency warnings.
2. Uses system components and semantic fonts/colors.
3. Has accessibility labels where meaning isn't textual; works at large Dynamic Type.
4. Handles loading, empty, error states; never loses user input.
5. No secrets in code; tokens in Keychain.
6. All strings localisable; numbers/dates formatted.
7. New APIs guarded for the deployment target.
