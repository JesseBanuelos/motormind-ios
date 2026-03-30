import Observation
import SwiftUI

@MainActor
@Observable
final class AddVehicleFormModel {
    var year = ""
    var make = ""
    var model = ""
    var errorMessage: String?

    var canSave: Bool {
        guard let yearValue = parsedYear else {
            return false
        }

        return yearValue > 1885
            && !make.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func submit(using onSave: (Int, String, String) async throws -> Void) async -> Bool {
        guard let yearValue = parsedYear else {
            errorMessage = "Please enter a valid year."
            return false
        }

        let trimmedMake = make.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedModel = model.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            try await onSave(yearValue, trimmedMake, trimmedModel)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "We could not save that vehicle right now. Try again."
            return false
        }
    }

    private var parsedYear: Int? {
        Int(year.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}

struct AddVehicleView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var form = AddVehicleFormModel()

    let onSave: (Int, String, String) async throws -> Void

    var body: some View {
        @Bindable var form = form

        NavigationStack {
            Form {
                Section("Vehicle details") {
                    TextField("Year", text: $form.year)
                        .keyboardType(.numberPad)
                        .textContentType(.none)

                    TextField("Make", text: $form.make)
                        .textInputAutocapitalization(.words)

                    TextField("Model", text: $form.model)
                        .textInputAutocapitalization(.words)
                }

                Section {
                    Text("Add the vehicle you want to keep in the garage. You can edit the saved details later when more data is available.")
                        .foregroundStyle(.secondary)
                }

                if let errorMessage = form.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Add vehicle")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { @MainActor in
                            let shouldDismiss = await form.submit(using: onSave)
                            if shouldDismiss {
                                dismiss()
                            }
                        }
                    }
                    .disabled(!form.canSave)
                }
            }
        }
    }
}
