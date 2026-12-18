---
name: required-fields
description: Self-contained guide for marking required/optional form fields and presenting validation errors - patterns and trade-offs, how Apple, Google, Microsoft, GOV.UK, IBM, Shopify and Atlassian do it, WCAG 3.3.x, and a SwiftUI field component. Use when designing, building or reviewing forms. Requires no internet access.
---

# Required fields & error presentation

How to show that a field is required, and what to do when the user gets it wrong. This file covers the options, how large companies' design systems handle it, and a recommendation for iOS apps.

> These design-system summaries reflect the guidance as of late 2026. Each company's own documentation is the source of truth.

---

## 1. Ways to mark required/optional fields

| # | Pattern | What it looks like | Pros | Cons | Best when |
|---|---|---|---|---|---|
| A | **Mark nothing, all fields required** | Short form, no markers | Cleanest UI | Only works if *every* field really is required | 1–4 fields (login, checkout, search) |
| B | **Mark optional fields** | `E-post (valfritt)` / placeholder "Optional" | Less noise, since most fields are usually required; no symbol to learn | Users must infer that the unmarked fields are required | Most forms where required fields are the majority |
| C | **Mark required fields with an asterisk** + legend | `Namn *` and "* = obligatoriskt" at the top | Widely recognised, especially on web | Visual noise; the asterisk must be explained and needs an accessible label | Long forms with many optional fields; web/enterprise |
| D | **Text label "Required"** | `Namn (obligatoriskt)` or placeholder "Required" | Explicit, no legend needed, reads well with VoiceOver | Takes space; placeholder vanishes while typing | Settings-style iOS forms (Apple Mail account setup uses "Required"/"Optional" placeholders) |
| E | **Disabled primary button** | Save/Next stays grey until required fields are valid | Prevents bad submits; very iOS-native | Users may not understand *why* it's disabled | Short sheets with few fields (Contacts, Calendar, Reminders) |
| F | **Enabled button + validation on submit** | Tap Save → errors highlighted, focus moves to the first error | Always clear what is missing; better accessibility | One extra round trip | Longer forms, government/regulated services |

**Rule of thumb:** mark whichever kind of field is in the minority, and never mix patterns in the same app.

---

## 2. How large companies do it

| Company / system | Required marking | Error presentation |
|---|---|---|
| **Apple (HIG and own apps)** | Rarely asterisks. Short forms have no markers and a disabled Done/Save button. Settings-style forms use "Required"/"Optional" as placeholder text. | Inline red text and an SF Symbol under the field. Alerts only for submit or server errors (e.g. wrong password). Passcode fields shake. Apple Account web forms outline the field in red with a message beneath it. |
| **Google (Material Design 3)** | Asterisk after the label, plus a note at the top that "*" means required. | Error state turns the outline and label red, adds a trailing error icon and replaces the supporting text with the error message. |
| **Microsoft (Fluent 2)** | Red asterisk on the label (`required` on the Field component). | Validation message under the field with an icon and error colour. |
| **GOV.UK Design System** | Marks **optional** fields with "(optional)" and doesn't use asterisks. Asks only for what is needed. | Error summary at the top of the page with links to each field, plus an inline message with an "Error:" prefix for screen readers. Validates on submit. |
| **IBM (Carbon)** | Recommends marking optional fields "(optional)" rather than required ones. | Red outline, error icon and helper text replaced by the error message. |
| **Shopify (Polaris)** | Optional asterisk (`requiredIndicator`). | Inline error under the field with an icon. Validates on blur or submit. |
| **Atlassian** | Asterisk, with the text "Required fields are marked with an asterisk" at the top. | Inline error message under the field. |
| **Stripe Checkout, Airbnb, Klarna (consumer apps)** | No markers: forms are short and everything shown is required. | Live formatting (card number, dates), errors shown when the user leaves the field, and Pay/Continue disabled or validated on tap. |

**Pattern across the industry:** consumer apps shorten the form and mark nothing. Design systems for many teams use an asterisk and a legend. Public-sector services mark optional fields and show an error summary.

---

## 3. Error presentation when the user types something wrong

1. **Timing:** validate when the user leaves the field or taps Submit, never on the first keystroke. Once a field has shown an error, re-validate live so the error disappears as soon as it is fixed.
2. **Placement:** directly under the field. On long forms, also add a summary at the top or move focus to the first error.
3. **Content:** say what's wrong **and** how to fix it, e.g. "Telefonnumret ska ha 10 siffror", not "Ogiltigt värde".
4. **Visual cues:** red colour + icon + text. Never use colour alone (WCAG 1.4.1).
5. **Keep the input.** Never clear a field because it is invalid.
6. **Accessibility:** VoiceOver must hear the error, either through `accessibilityValue`/hint on the field or an `AccessibilityNotification.Announcement`.
7. **Prevention first:** use the right keyboard, `textContentType`/AutoFill and as-you-type formatting so fewer errors happen.
8. **Server errors:** map them to the right field when possible; otherwise show an alert with "Try Again".

### WCAG / Swedish public sector (DOS-lagen)

Public-sector apps in Sweden must meet WCAG 2.1 AA (EN 301 549). These criteria apply here:

- **3.3.1 Error Identification:** the error must be identified and described in text.
- **3.3.2 Labels or Instructions:** required fields must be indicated in a way that does not rely on colour or on an unexplained symbol alone.
- **3.3.3 Error Suggestion:** suggest how to fix the error when you know the fix.
- **1.4.1 Use of Color** and **4.1.3 Status Messages:** errors are announced to screen readers.

For a government agency app, **pattern B or C combined with F** (an enabled button, validation on submit, focus moved to the first error) is the safest choice.

---

## 4. Recommendation for iOS apps

| Form | Recommended combination |
|---|---|
| Sheet with 1–5 fields (create item, login) | **A + E**: no markers, Save disabled until valid, inline errors on blur |
| Settings-style form | **D**: "Required"/"Optional" placeholders (or a label), inline errors |
| Long form / public sector | **B (or C) + F**: mark optional fields, enabled button, validate on submit, focus the first error, VoiceOver announcement |

---

## 5. SwiftUI: reusable field with required state and inline error

```swift
struct ValidatedField: View {
    let title: String
    @Binding var text: String
    var isRequired = true
    var validate: (String) -> String? = { _ in nil }   // returns error message or nil
    @Binding var showErrors: Bool                        // set true on submit

    @State private var touched = false
    @FocusState private var focused: Bool

    private var error: String? {
        guard touched || showErrors else { return nil }
        if isRequired && text.trimmingCharacters(in: .whitespaces).isEmpty {
            return "\(title) måste fyllas i"
        }
        return validate(text)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            TextField(title, text: $text, prompt: Text(isRequired ? "Obligatoriskt" : "Valfritt"))
                .focused($focused)
                .onChange(of: focused) { _, isFocused in if !isFocused { touched = true } }
                .accessibilityValue(error ?? "")

            if let error {
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .transition(.opacity)
            }
        }
        .animation(.default, value: error)
        .onChange(of: error) { _, new in
            if let new, showErrors { AccessibilityNotification.Announcement(new).post() }
        }
    }
}
```

**Usage, pattern F (validate on submit and focus the first error):**

```swift
@State private var showErrors = false

Button("Skicka") {
    showErrors = true
    guard formIsValid else {
        // move @FocusState to the first invalid field
        return
    }
    submit()
}
```

**Usage, pattern E:** keep `showErrors = false` and add `.disabled(!formIsValid)` to the button. Errors then appear only after the user leaves a field.
