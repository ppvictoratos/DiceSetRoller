//
//  SetEditorView.swift
//  DiceSetRoller
//
//  Created on 2025-12-06
//

import SwiftUI

struct SetEditorView: View {
    let diceType: DiceType
    @ObservedObject var diceManager: DiceManager

    @Environment(\.dismiss) private var dismiss

    @State private var setName: String = ""
    @State private var faceMeanings: [Int: String] = [:]

    var existingSet: DiceSet?

    init(diceType: DiceType, diceManager: DiceManager, existingSet: DiceSet? = nil) {
        self.diceType = diceType
        self.diceManager = diceManager
        self.existingSet = existingSet

        _setName = State(initialValue: existingSet?.name ?? "")
        _faceMeanings = State(initialValue: existingSet?.faceMeanings ?? [:])
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Set Name")
                                .font(.headline)
                                .foregroundColor(.textColor)

                            TextField("Enter set name", text: $setName)
                                .textFieldStyle(CustomTextFieldStyle())
                        }

                        VStack(alignment: .leading, spacing: 16) {
                            Text("Face Meanings")
                                .font(.headline)
                                .foregroundColor(.textColor)

                            ForEach(1...diceType.sides, id: \.self) { face in
                                HStack(spacing: 12) {
                                    Text("\(face)")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.bronze)
                                        .frame(width: 30)

                                    TextField("Meaning for face \(face)", text: binding(for: face))
                                        .textFieldStyle(CustomTextFieldStyle())
                                }
                            }
                        }

                        Spacer(minLength: 40)

                        Button(action: saveSet) {
                            Text(existingSet == nil ? "Create Set" : "Update Set")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.textColor)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(canSave ? Color.bronze : Color.bronze.opacity(0.3))
                                )
                        }
                        .disabled(!canSave)
                    }
                    .padding()
                }
            }
            .navigationTitle(existingSet == nil ? "New \(diceType.displayName) Set" : "Edit Set")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.bronze)
                }
            }
        }
    }

    private var canSave: Bool {
        !setName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func binding(for face: Int) -> Binding<String> {
        Binding(
            get: { faceMeanings[face] ?? "" },
            set: { faceMeanings[face] = $0 }
        )
    }

    private func saveSet() {
        let trimmedName = setName.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        let cleanedMeanings = faceMeanings.filter { !$0.value.isEmpty }

        if let existing = existingSet {
            let updatedSet = DiceSet(
                id: existing.id,
                name: trimmedName,
                diceType: diceType,
                faceMeanings: cleanedMeanings,
                createdAt: existing.createdAt
            )
            diceManager.updateSet(updatedSet)
        } else {
            let newSet = DiceSet(
                name: trimmedName,
                diceType: diceType,
                faceMeanings: cleanedMeanings
            )
            diceManager.addSet(newSet)
        }

        dismiss()
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(12)
            .background(Color.cardBackground)
            .foregroundColor(.textColor)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.bronze.opacity(0.3), lineWidth: 1)
            )
    }
}

#Preview {
    SetEditorView(diceType: .d6, diceManager: DiceManager())
}
