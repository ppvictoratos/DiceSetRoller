//
//  SetSelectorView.swift
//  DiceSetRoller
//
//  Created on 2025-12-06
//

import SwiftUI

struct SetSelectorView: View {
    let diceType: DiceType
    @ObservedObject var diceManager: DiceManager

    @Binding var showEditor: Bool
    @Environment(\.dismiss) private var dismiss

    @State private var setToEdit: DiceSet?

    private var sets: [DiceSet] {
        diceManager.getSets(for: diceType)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.background
                    .ignoresSafeArea()

                if sets.isEmpty {
                    VStack(spacing: 20) {
                        Text("No sets created yet")
                            .font(.headline)
                            .foregroundColor(.textColor.opacity(0.6))

                        Button(action: {
                            dismiss()
                            showEditor = true
                        }) {
                            Text("Create First Set")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.textColor)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.bronze)
                                )
                        }
                    }
                } else {
                    List {
                        ForEach(sets) { set in
                            SetRow(
                                set: set,
                                isActive: diceManager.activeSets[diceType]?.id == set.id,
                                onSelect: {
                                    diceManager.setActiveSet(set, for: diceType)
                                    dismiss()
                                },
                                onEdit: {
                                    setToEdit = set
                                },
                                onDelete: {
                                    diceManager.deleteSet(set)
                                }
                            )
                            .listRowBackground(Color.cardBackground)
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Select \(diceType.displayName) Set")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        dismiss()
                        showEditor = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(.bronze)
                    }
                }

                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.bronze)
                }
            }
            .sheet(item: $setToEdit) { set in
                SetEditorView(diceType: diceType, diceManager: diceManager, existingSet: set)
            }
        }
    }
}

struct SetRow: View {
    let set: DiceSet
    let isActive: Bool
    let onSelect: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(set.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.textColor)

                Text("\(set.faceMeanings.count) faces defined")
                    .font(.system(size: 12))
                    .foregroundColor(.bronze.opacity(0.7))
            }

            Spacer()

            if isActive {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.bronze)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onSelect()
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }

            Button(action: onEdit) {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.bronze)
        }
    }
}

#Preview {
    SetSelectorView(diceType: .d6, diceManager: DiceManager(), showEditor: .constant(false))
}
