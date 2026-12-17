# Human Interface Guidelines (HIG) — summary

Official source: https://developer.apple.com/design/human-interface-guidelines

## Core principles

- **Hierarchy** — controls and interface elements elevate and distinguish the content beneath them.
- **Harmony** — UI aligns with the concentric design of hardware and software (rounded shapes that fit the device corners).
- **Consistency** — follow platform conventions so the design adapts across window sizes and displays.
- Older but still valid ideas: **clarity** (legible text, precise icons), **deference** (UI supports content, doesn't compete with it), **depth** (layers and motion communicate hierarchy).

## Liquid Glass (iOS 26 →, refined in iOS 27)

- Introduced at WWDC 2025 for iOS 26, iPadOS 26, macOS Tahoe 26, watchOS 26 and tvOS 26. It is a translucent material that adapts its color to the content behind it and to light/dark environments.
- Liquid Glass is for the **navigation layer** that floats above content: tab bars, toolbars, navigation bars, sidebars, sheets, menus, buttons in bars. **Don't** apply it to content itself (list rows, cards, media).
- Standard components adopt it automatically when built with the current SDK. Custom glass should use the system APIs (`.glassEffect()` in SwiftUI, `UIGlassEffect` in UIKit) — not custom blur views.
- Don't stack glass on glass. Group related controls in one glass container.
- Tab bars shrink while scrolling and expand when scrolling back up — let the system do this; don't fight it.
- **iOS 27 refinements (WWDC 2026):** better legibility (stronger diffusion of busy content behind glass, darkened edge, brighter highlights), better adaptation to Reduce Transparency and Increase Contrast, a uniform top toolbar when content scrolls under floating bars (adjustable via scroll edge effect APIs), sharper icon rendering, and a user-facing transparency slider in Settings (from clear to fully tinted). Apps using standard components get most of this without recompiling.
- Design implication: never rely on glass translucency for legibility or meaning. Users can make it fully tinted or reduce transparency.

## Layout

- Respect **safe areas** and **layout margins**. Don't put interactive controls in the home indicator area or under the Dynamic Island.
- Support all iPhone sizes, and iPad multitasking/resizable windows if you support iPad. Use size classes and adaptive layouts, not fixed device sizes.
- Keep primary content and actions reachable; the bottom of the screen is easiest to reach with one hand.
- Use standard spacing; align content to a consistent grid.

## Navigation

Pick one primary structure:

| Pattern | When | Component |
|---|---|---|
| **Tab bar** | 2–5 top-level, peer sections | `TabView` |
| **Hierarchical** (drill-down) | list → detail | `NavigationStack` |
| **Sidebar / split view** | iPad, larger content sets | `NavigationSplitView` |

Rules:
- Tabs are for navigation, never for actions. Don't hide or disable tabs; show an empty state instead.
- Keep the back button; use a short, clear title in the nav bar. Large titles at the top level, inline titles deeper down.
- Preserve each tab's navigation state when switching tabs.
- Search: use `.searchable` / the system search field. In iOS 26+ search can live in the tab bar (`Tab(role: .search)`).

## Modality (sheets, full-screen, popovers)

Use a modal only for a **self-contained task** (create item, edit, compose, pick something).

- Default: **sheet** (`.sheet`). Use detents (`.medium`, `.large`) when partial height is enough.
- Full-screen cover only for immersive content or multi-step flows (camera, video, onboarding).
- A modal for creating/editing has **Cancel** (leading) and **Done/Save/Add** (trailing, prominent) in the toolbar.
- If the user has entered data and taps Cancel or swipes down, confirm discarding (`.interactiveDismissDisabled(hasChanges)` + confirmation dialog).
- Avoid modals on top of modals.

## Alerts, action sheets, confirmation dialogs

- **Alert**: critical info that needs a decision or acknowledgement — e.g. a save failed, a destructive action to confirm, a lost connection that blocks the task. Short title, optional one-line message, max 2–3 buttons.
- Button text is a verb ("Delete", "Try Again"), not "Yes/No". The destructive button uses `role: .destructive`; the cancel button `role: .cancel`.
- **Don't** use alerts for success, tips, or information shown elsewhere.
- **Confirmation dialog** (action sheet) for choosing among actions or confirming a destructive action that was user-initiated ("Discard Changes", "Delete Photo").

## Typography

- System font **San Francisco** (SF Pro, SF Compact, SF Mono, New York). Use text styles (`.largeTitle`, `.title`, `.headline`, `.body`, `.callout`, `.subheadline`, `.footnote`, `.caption`) — they scale with Dynamic Type.
- Default body size is 17 pt; don't go below 11 pt.
- Custom fonts must still scale (`Font.custom(_:size:relativeTo:)` / `UIFontMetrics`).

## Color & materials

- Use **semantic/system colors** (`.primary`, `.secondary`, `Color(.systemBackground)`, `.tint`) so Light/Dark Mode and Increase Contrast work.
- Pick one **accent (tint) color** for interactive elements. Don't use the same color for interactive and non-interactive elements.
- Never convey information by color alone — add text, icons or shape.
- Contrast at least 4.5:1 for normal text, 3:1 for large text (see accessibility.md).

## Icons & SF Symbols

- Prefer **SF Symbols** for interface icons; they match text weight and scale with Dynamic Type. Use rendering modes (monochrome, hierarchical, palette, multicolor) consistently.
- App icon: build with **Icon Composer** (layered, supports Liquid Glass; iOS 27 adds more layer and refraction options). Provide default, dark, clear and tinted appearances. No text-heavy icons, no screenshots of UI.

## Lists & tables

- Use `List`/`Form` styles (`.insetGrouped` for settings-like screens).
- Swipe actions for frequent row actions; leading swipe for non-destructive, trailing for delete.
- Support pull-to-refresh (`.refreshable`) for remote content.
- Show **empty states** that explain what goes here and offer the main action.

## Buttons & controls

- Use system button styles (`.borderedProminent` for the primary action, `.bordered`, `.plain`). One prominent action per view.
- Labels: short verbs in title case in English ("Add Item"), sentence style in Swedish ("Lägg till objekt").
- Disable a button only when it's obvious why; otherwise allow tap and explain what's missing.

## Motion & feedback

- Animations should be quick, purposeful and interruptible. Respect **Reduce Motion**.
- Haptics: use system feedback (`.sensoryFeedback` in SwiftUI, `UINotificationFeedbackGenerator`) sparingly and for meaningful events (success, warning, error, selection).

## Onboarding & launch

- Launch screen should look like the first screen without content — no splash logos or ads.
- Keep onboarding short and skippable; teach in context instead of long tutorials.
- Don't ask for ratings, permissions or sign-in before the user has seen value (unless the app is useless without an account).

## Widgets, Live Activities, notifications (short)

- Widgets: glanceable, show the most relevant info, deep-link to the right place. Support the system appearances (tinted/clear).
- Live Activities: for ongoing tasks with a clear end (delivery, timer, sports). Not for marketing — App Review guideline 4.5.3 now bars spam/phishing/unsolicited messages via Live Activities.
- Notifications: timely, personal, actionable. Use notification categories/actions; don't send marketing without explicit opt-in.
