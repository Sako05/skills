// RegistrationForm.swift
// Several required fields, Apple style:
//  - "Obligatoriskt"/"Valfritt" as placeholder text
//  - Fortsätt is always enabled; tapping it validates every field at once
//  - Each field shows its own inline error (icon + text, not just colour)
//  - A counter ("3 fält behöver rättas") summarises the errors
//  - Focus jumps to the first invalid field, and VoiceOver announces the count
//  - Errors disappear live as soon as a field becomes valid
// Requires iOS 17+.

import SwiftUI

// MARK: - Model

enum Field: Hashable, CaseIterable {
    case name, personnummer, phone, email, message

    var label: String {
        switch self {
        case .name: "Namn"
        case .personnummer: "Personnummer"
        case .phone: "Telefon"
        case .email: "E-post"
        case .message: "Meddelande"
        }
    }

    var isRequired: Bool { self != .message }

    var placeholder: String {
        switch self {
        case .personnummer: "ÅÅÅÅMMDD-XXXX"
        default: isRequired ? "Obligatoriskt" : "Valfritt"
        }
    }

    /// Returns an error message, or nil if the value is valid. Only one message per field.
    func validate(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        let digits = value.filter(\.isNumber)
        switch self {
        case .name:
            return trimmed.isEmpty ? "Ange ditt namn" : nil
        case .personnummer:
            if trimmed.isEmpty { return "Ange ditt personnummer" }
            return digits.count == 12 ? nil : "Personnumret ska ha 12 siffror"
        case .phone:
            if trimmed.isEmpty { return "Ange ditt telefonnummer" }
            return digits.count >= 8 ? nil : "Telefonnumret ska ha minst 8 siffror"
        case .email:
            if trimmed.isEmpty { return "Ange din e-postadress" }
            return trimmed.wholeMatch(of: /\S+@\S+\.\S+/) != nil ? nil : "Ange en e-postadress som namn@exempel.se"
        case .message:
            return nil
        }
    }
}

// MARK: - View

struct RegistrationForm: View {
    @State private var values: [Field: String] = [:]
    @State private var submitted = false
    @FocusState private var focus: Field?

    var onSubmit: ([Field: String]) -> Void = { _ in }

    private func binding(_ field: Field) -> Binding<String> {
        Binding(get: { values[field, default: ""] }, set: { values[field] = $0 })
    }

    private func error(_ field: Field) -> String? {
        submitted ? field.validate(values[field, default: ""]) : nil
    }

    private var invalidFields: [Field] {
        Field.allCases.filter { $0.validate(values[$0, default: ""]) != nil }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(Field.allCases, id: \.self) { field in
                        FieldRow(field: field, text: binding(field), error: error(field))
                            .focused($focus, equals: field)
                            .submitLabel(field == .message ? .done : .next)
                            .onSubmit { focus = next(after: field) }
                    }
                } footer: {
                    if submitted, !invalidFields.isEmpty {
                        let n = invalidFields.count
                        Label(n == 1 ? "1 fält behöver rättas" : "\(n) fält behöver rättas",
                              systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    Button("Fortsätt", action: submit)
                        .frame(maxWidth: .infinity)
                        .bold()
                }
            }
            .navigationTitle("Registrering")
            .navigationBarTitleDisplayMode(.inline)
            .animation(.default, value: submitted ? invalidFields : [])
            .sensoryFeedback(.error, trigger: submitted && !invalidFields.isEmpty)
        }
    }

    private func submit() {
        submitted = true
        let invalid = invalidFields
        guard let first = invalid.first else {
            onSubmit(values)
            return
        }
        focus = first
        let text = invalid.count == 1 ? "1 fält behöver rättas" : "\(invalid.count) fält behöver rättas"
        AccessibilityNotification.Announcement(text).post()
    }

    private func next(after field: Field) -> Field? {
        let all = Field.allCases
        guard let i = all.firstIndex(of: field), i + 1 < all.count else { return nil }
        return all[i + 1]
    }
}

// MARK: - Row

private struct FieldRow: View {
    let field: Field
    @Binding var text: String
    let error: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            LabeledContent {
                TextField(field.placeholder, text: $text)
                    .modifier(InputTraits(field: field))
            } label: {
                Text(field.label)
                    .foregroundStyle(error == nil ? Color.primary : Color.red)
            }

            if let error {
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .transition(.opacity)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(error.map { "Fel: \($0)" } ?? "")
    }
}

private struct InputTraits: ViewModifier {
    let field: Field

    func body(content: Content) -> some View {
        switch field {
        case .name:
            content.textContentType(.name).textInputAutocapitalization(.words)
        case .personnummer:
            content.keyboardType(.numberPad)
        case .phone:
            content.keyboardType(.phonePad).textContentType(.telephoneNumber)
        case .email:
            content.keyboardType(.emailAddress).textContentType(.emailAddress)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
        case .message:
            content
        }
    }
}

#Preview {
    RegistrationForm()
}
