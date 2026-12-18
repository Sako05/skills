---
name: apple-platform-guidelines
description: Self-contained guide for designing and coding iOS/iPadOS apps the Apple way - Human Interface Guidelines, Liquid Glass, UX patterns (forms, feedback, navigation, alerts), accessibility, Swift/SwiftUI coding rules, App Review Guidelines and privacy. Use whenever designing, writing, reviewing or preparing Swift/SwiftUI/UIKit apps for the App Store. Requires no internet access.
---

# Apple Platform Guidelines (offline reference)

This skill is complete on its own. Do not try to look anything up online unless the user asks. It summarises Apple's guidance as of **December 2026** (iOS 27 / Xcode 26+). Apple's own documents are the source of truth; when in doubt, say so and point to the official page.

When rules conflict, the priority order is:

1. **App Review & legal requirements** (the app must be allowed on the store; privacy is not optional)
2. **Accessibility** (usable for everyone: VoiceOver, Dynamic Type, contrast)
3. **Platform conventions** (behave like a native iOS app; use system components)
4. **Brand / custom visuals** (last; never at the cost of 1–3)

---

## Reference files

Read the file that matches the task before answering. Several may apply.

| File | Use when |
|---|---|
| [references/human-interface-guidelines.md](references/human-interface-guidelines.md) | Layout, navigation, Liquid Glass, typography, color, icons, modality, alerts |
| [references/forms-and-feedback.md](references/forms-and-feedback.md) | Forms, input, validation, save/submit flows, confirmations, errors, loading, haptics |
| [references/required-fields.md](references/required-fields.md) | Marking required/optional fields, inline error presentation, how Apple/Google/Microsoft/GOV.UK etc. do it, WCAG 3.3.x |
| [references/accessibility.md](references/accessibility.md) | VoiceOver, Dynamic Type, contrast, motion, touch targets, testing |
| [references/app-review-guidelines.md](references/app-review-guidelines.md) | Preparing a submission, common rejections, recent rule changes |
| [references/privacy-and-permissions.md](references/privacy-and-permissions.md) | Permissions, purpose strings, privacy manifest, ATT, account deletion, sign-in |
| [references/swiftui-coding.md](references/swiftui-coding.md) | Writing or reviewing Swift/SwiftUI code: state, concurrency, data, localisation, testing |

---

## The ten rules to always apply

1. **Use system components first** (`NavigationStack`, `TabView`, `List`, `Form`, `.sheet`, `.toolbar`, `.searchable`, `Menu`). They get Liquid Glass, accessibility and future OS changes for free.
2. **Content first.** Controls float above content; don't hide content behind custom chrome or decorative backgrounds behind bars.
3. **Minimum touch target 44 × 44 pt.** Visually smaller controls still need a 44 pt hit area.
4. **Support Dynamic Type, Dark Mode and both orientations/size classes** where the app supports them. Never hard-code font sizes or colors that ignore the system.
5. **Show results instead of confirmations.** After a successful save, dismiss and show the new item. Don't add an "Success!" alert (see forms-and-feedback.md).
6. **Alerts are for important, actionable information** — errors that block, destructive confirmations. Not for success messages or tips.
7. **Destructive actions need confirmation or undo.** Use `role: .destructive` and a confirmation dialog, or offer undo.
8. **Ask for permissions in context**, right before the feature needs them, with a clear purpose string. Never on first launch "just in case".
9. **Never lose user input.** Keep form data on errors, warn before discarding edits, restore state.
10. **Every app with account creation must offer account deletion inside the app.**

---

## How to respond

- When the user asks a UX question ("do we need a confirmation dialog?"), answer with the iOS convention first, then the reasoning, then the exceptions.
- When writing SwiftUI/UIKit code, use system components and semantic styles (`.font(.body)`, `Color.primary`, `.tint`) and include accessibility modifiers where meaning isn't obvious.
- When reviewing a screen or code, check it against the ten rules above and the relevant reference file, and list concrete issues with fixes.
- Clearly separate **requirements** (App Review, legal, privacy) from **recommendations** (HIG best practice).
