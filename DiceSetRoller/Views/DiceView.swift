//
//  DiceView.swift
//  DiceSetRoller
//
//  Created on 2025-12-06
//

import SwiftUI

// MARK: - Extracted Equatable Die Face (avoids recalculating gradient/shadow)
struct DieFaceView: View, Equatable {
    let iconName: String
    var isPressed: Bool = false

    static func == (lhs: DieFaceView, rhs: DieFaceView) -> Bool {
        lhs.iconName == rhs.iconName && lhs.isPressed == rhs.isPressed
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient.metalSheen)
                .frame(width: 60, height: 60)
                .shadow(color: .black.opacity(0.4), radius: 4, x: 2, y: 2)

            Image(systemName: iconName)
                .font(.system(size: 30))
                .foregroundColor(.textColor.opacity(0.9))
        }
        .scaleEffect(isPressed ? 0.85 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: isPressed)
    }
}

// MARK: - DiceView
struct DiceView: View {
    let diceType: DiceType
    @ObservedObject var diceManager: DiceManager

    @State private var rotationAngle: Double = 0
    @State private var showSetSelector: Bool = false
    @State private var showSetEditor: Bool = false
    @State private var isPressed: Bool = false

    private var activeSet: DiceSet? {
        diceManager.activeSets[diceType]
    }

    var body: some View {
        HStack(spacing: 12) {
            // Rollable area (die + info)
            HStack(spacing: 16) {
                DieFaceView(iconName: diceType.iconName, isPressed: isPressed)
                    .rotation3DEffect(
                        .degrees(rotationAngle),
                        axis: (x: 0, y: 1, z: 0)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(diceType.displayName)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.textColor)

                    if let activeSet {
                        Text(activeSet.name)
                            .font(.system(size: 14))
                            .foregroundColor(.bronze)
                    } else {
                        Text("No set selected")
                            .font(.system(size: 14))
                            .foregroundColor(.bronze.opacity(0.6))
                    }
                }

                Spacer()
            }
            .contentShape(Rectangle())
            .gesture(
                LongPressGesture(minimumDuration: 0.3)
                    .onChanged { _ in
                        if !isPressed && activeSet != nil {
                            isPressed = true
                            diceManager.haptic.impactOccurred()
                            diceManager.haptic.prepare()
                        }
                    }
                    .onEnded { _ in
                        isPressed = false
                        if activeSet != nil {
                            handleRoll()
                        }
                    }
            )

            // Set manager button (separate, no gesture conflict)
            Button {
                openSetManager()
            } label: {
                Image(systemName: "list.bullet")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.bronze)
                    .frame(width: 40, height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.background.opacity(0.5))
                    )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBackground)
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        )
        .sheet(isPresented: $showSetSelector) {
            SetSelectorView(diceType: diceType, diceManager: diceManager, showEditor: $showSetEditor)
        }
        .sheet(isPresented: $showSetEditor) {
            SetEditorView(diceType: diceType, diceManager: diceManager)
        }
    }

    private func openSetManager() {
        let sets = diceManager.getSets(for: diceType)
        if sets.isEmpty {
            showSetEditor = true
        } else {
            showSetSelector = true
        }
    }

    private func handleRoll() {
        diceManager.haptic.impactOccurred(intensity: 0.7)
        diceManager.haptic.prepare()

        withAnimation(.easeInOut(duration: 0.5)) {
            rotationAngle += 360
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            diceManager.roll(diceType)
        }
    }
}

#Preview {
    DiceView(diceType: .d6, diceManager: DiceManager())
        .padding()
        .background(Color.background)
}
