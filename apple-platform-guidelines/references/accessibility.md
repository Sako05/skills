# Accessibility on Apple platforms

Official source: https://developer.apple.com/design/human-interface-guidelines/accessibility

Accessibility is a requirement for quality, and for public-sector apps in the EU/Sweden it is also a legal requirement (Web Accessibility Directive / DOS-lagen; EN 301 549 applies to apps too). Target **WCAG 2.1 AA** (2.2 where possible).

## Checklist (apply to every screen)

### VoiceOver
- Every interactive element has a meaningful **label** ("Delete item", not "trash" or "button").
- Icon-only buttons: `Button { } label: { Image(systemName: "trash") }.accessibilityLabel("Radera")` — or use `Label("Radera", systemImage: "trash")` which provides the text automatically.
- Use **hints** only when the result isn't obvious (`.accessibilityHint`).
- Values for controls with state (`.accessibilityValue("3 av 5")`).
- Group related elements (`.accessibilityElement(children: .combine)`) so a list row reads as one sentence.
- Hide decorative images (`Image(decorative:)` / `.accessibilityHidden(true)`).
- Mark headings (`.accessibilityAddTraits(.isHeader)`) so rotor navigation works.
- Custom actions for swipe actions/gestures (`.accessibilityAction(named:)`) — gestures alone are not accessible.
- Announce async changes (errors, saved, loaded): `AccessibilityNotification.Announcement("Sparat").post()`.
- Logical reading order; use `.accessibilitySortPriority` only if layout order is wrong.

### Dynamic Type
- Use text styles, never fixed sizes. Test at the largest **accessibility sizes** (AX1–AX5).
- Layouts must reflow: switch `HStack` to `VStack` at large sizes (`@Environment(\.dynamicTypeSize)` + `.isAccessibilitySize`, or `ViewThatFits`).
- No truncation of important text; allow multiple lines (`.lineLimit(nil)`).
- Scale custom spacing/icons with `@ScaledMetric`.

### Color & contrast
- Text contrast ≥ **4.5:1** (normal) and ≥ **3:1** (large text ≥ 18 pt regular / 14 pt bold, and UI components/graphics).
- Don't rely on color alone (errors need text/icon; charts need patterns/labels).
- Support **Increase Contrast** (`@Environment(\.colorSchemeContrast)`) and **Dark Mode** with semantic colors.
- Liquid Glass: never place important text where legibility depends on the background; respect **Reduce Transparency** (`\.accessibilityReduceTransparency`).

### Motion
- Respect **Reduce Motion** (`\.accessibilityReduceMotion`): replace slides/zooms/parallax with fades or nothing.
- No auto-playing flashing content (no more than 3 flashes per second).

### Touch & interaction
- Targets ≥ **44 × 44 pt**, with spacing between them.
- Don't require complex gestures (multi-finger, precise drag) without a simple alternative.
- Don't time out user input without warning and a way to extend.
- Support **Voice Control** (visible labels match accessibility labels) and **Full Keyboard Access** on iPad.

### Forms
- Every field has a label that VoiceOver reads (not only a placeholder).
- Errors are announced and associated with the field.
- Use `textContentType` so AutoFill works (helps motor and cognitive accessibility).

## Testing

- **Accessibility Inspector** (Xcode → Open Developer Tool) — audit for missing labels, contrast, small targets.
- Automated: `XCUIApplication().performAccessibilityAudit()` in UI tests (Xcode 15+).
- Manual: run the main flows with VoiceOver on, at the largest text size, with Reduce Motion and Increase Contrast on, in Dark Mode.
- Xcode Previews: preview with `.dynamicTypeSize(.accessibility3)` and `.environment(\.colorScheme, .dark)`.

## App Store Accessibility Nutrition Labels

App Store product pages can show which accessibility features the app supports (VoiceOver, Voice Control, Larger Text, Dark Interface, Sufficient Contrast, Reduced Motion, Captions, Audio Descriptions…). Only declare features that work across the app's common tasks.
