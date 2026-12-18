# Forms, input & feedback on iOS

## The standard "create item" flow

**Question that keeps coming up:** after a user fills in a form (e.g. ID, name, phone number) and taps "Register/Save", do we need a confirmation dialog, or is it enough to return to the start/list screen where the new item shows?

**Answer: no confirmation dialog.** iOS convention (Contacts, Calendar, Reminders, Notes) is:

1. The form opens as a **sheet** with **Cancel** (leading) and **Add/Save** (trailing) in the toolbar.
2. Tapping Save → validate → save → **dismiss the sheet**.
3. The user lands on the list/start screen and **the new item is visible**. That *is* the confirmation.

A "Saved!" alert adds a tap and no information. The HIG reserves alerts for important, actionable information.

### Make the result obvious

- Scroll to the new item and briefly highlight it (animated insertion, short background highlight).
- Optional success haptic: `.sensoryFeedback(.success, trigger: savedID)` (SwiftUI) or `UINotificationFeedbackGenerator().notificationOccurred(.success)`.
- If you navigate to the new item's detail view instead, that's also a fine pattern (e.g. Contacts shows the new card).

### When some message *is* justified

| Situation | Pattern |
|---|---|
| Save failed (network, server, validation on server) | Alert or inline error, **keep the user's input**, offer "Try Again" |
| New item is not visible where the user lands (filter, sort, other tab) | Short non-blocking banner/toast ("Added to Archive" + "Show") |
| The user needs info from the result (receipt number, generated ID, booking code) | A result/receipt screen |
| Long-running background save | Progress in place, then result in the list; notification only if user left the app |
| Destructive or irreversible action **before** it happens | Confirmation dialog with `role: .destructive` |
| Cancel/swipe-down with unsaved changes | Confirmation dialog: "Discard Changes" / "Keep Editing" |

## Form layout

- Use `Form` with `Section`s and clear section headers/footers. Footers explain rules ("Phone number is used for SMS codes").
- Labels: visible labels or descriptive placeholders; placeholders alone disappear when typing — prefer `LabeledContent` or a label + field for important data.
- Order fields logically; required fields first. Avoid asking for data you don't need.
- Put the primary action in the navigation bar (sheet) or as one prominent button at the bottom (full screen).

## Input helpers (do these every time)

| Field | Keyboard | Content type | Other |
|---|---|---|---|
| Name | default | `.name` / `.givenName` / `.familyName` | `.textInputAutocapitalization(.words)` |
| Email | `.emailAddress` | `.emailAddress` | autocapitalization `.never`, autocorrection off |
| Phone | `.phonePad` | `.telephoneNumber` | format as the user types, accept spaces/+ |
| Numeric ID | `.numberPad` (or `.asciiCapableNumberPad`) | — | — |
| Swedish personnummer | `.numberPad` | — | accept with/without dash, validate checksum (Luhn) |
| Password | default | `.password` / `.newPassword` | `SecureField`, enables Password AutoFill & strong passwords |
| One-time code | `.numberPad` | `.oneTimeCode` | auto-fill from SMS/mail |
| Address | default | `.fullStreetAddress`, `.postalCode`, `.addressCity` | |

- Set `submitLabel` (`.next`, `.done`) and move focus with `@FocusState` so Return goes to the next field.
- Focus the first field when the sheet opens.
- Numeric pads have no Return key — provide a toolbar "Done"/"Next" (`ToolbarItemGroup(placement: .keyboard)`).
- Make sure the keyboard never covers the active field (system `Form`/`ScrollView` handles this; custom layouts must too).

## Validation

- **Validate inline, close to the field**, as soon as the user leaves the field (or when they tap Save) — not on every keystroke for formats that are invalid until complete.
- Error message under the field: what's wrong and how to fix it ("Phone number must have 10 digits"). Use text + icon, not only red color. Announce for VoiceOver (`AccessibilityNotification.Announcement`).
- Disable Save until required fields are filled **or** allow tapping and highlight what's missing — both are accepted; be consistent. If disabled, it must be obvious why.
- Server errors: map to the right field when possible; otherwise an alert with a clear message and "Try Again".
- For the options for marking required fields, how large companies do it, and a reusable SwiftUI field, see the separate `required-fields` skill in this repo.

## Saving & loading states

- While saving: disable the Save button and show progress (spinner in the button or `ProgressView` in the toolbar) to prevent double submits.
- Use optimistic UI when the save almost always succeeds; roll back with a clear error if it fails.
- Never discard what the user typed after an error. Consider draft persistence for long forms.
- Loading screens: show skeleton/placeholder or `ProgressView` for > ~0.5 s; show an empty state if there's no data; show an error state with retry if loading fails.

## Delete & undo

- Delete via swipe action, context menu or edit mode. Confirm only if the action is irreversible **and** costly; otherwise prefer immediate delete + **undo** (shake-to-undo / toolbar undo / toast with "Undo").
- Destructive buttons use `role: .destructive` (red).

## Feedback channels — when to use which

| Channel | Use for | Avoid for |
|---|---|---|
| Visible result in UI | Default confirmation of success | — |
| Inline message | Validation, field errors, empty states | Critical blocking errors |
| Banner/toast (custom, non-blocking) | Success when result isn't visible; undo | Errors that need action |
| Alert | Blocking errors, destructive confirmation | Success, tips |
| Confirmation dialog | Choosing/confirming actions | Information |
| Haptics | Success/warning/error/selection | Every tap |
| Notification | Events while app is in background | Confirming something the user just did in-app |

## SwiftUI sketch

```swift
struct AddItemView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var phone = ""
    @State private var isSaving = false
    @State private var errorMessage: String?
    var onSave: (Item) async throws -> Void

    private var hasChanges: Bool { !name.isEmpty || !phone.isEmpty }
    private var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && phone.count >= 8 }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Namn", text: $name)
                    .textContentType(.name)
                    .submitLabel(.next)
                TextField("Telefonnummer", text: $phone)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
            }
            .navigationTitle("Nytt objekt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Avbryt") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving { ProgressView() } else {
                        Button("Spara") { Task { await save() } }
                            .disabled(!isValid)
                    }
                }
            }
            .interactiveDismissDisabled(hasChanges)
            .alert("Kunde inte spara", isPresented: .constant(errorMessage != nil)) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: { Text(errorMessage ?? "") }
        }
    }

    private func save() async {
        isSaving = true
        defer { isSaving = false }
        do {
            try await onSave(Item(name: name, phone: phone))
            dismiss()               // the list shows the new item = confirmation
        } catch {
            errorMessage = error.localizedDescription  // input is kept
        }
    }
}
```

(For a full "discard changes?" flow, replace the Cancel action with a `confirmationDialog` when `hasChanges` is true.)
