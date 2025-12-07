//
//  RollResultView.swift
//  DiceSetRoller
//
//  Created on 2025-12-06
//

import SwiftUI

// MARK: - Single Roll Result
struct RollResultView: View {
    let roll: DiceRoll
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }

            VStack(spacing: 16) {
                Image(systemName: roll.diceType.iconName)
                    .font(.system(size: 34))
                    .foregroundColor(.bronze)

                Text("\(roll.value)")
                    .font(.system(size: 54, weight: .bold, design: .rounded))
                    .foregroundColor(.textColor)

                Text(roll.diceType.displayName)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.textColor.opacity(0.6))

                if !roll.meaning.isEmpty {
                    Text(roll.meaning)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.bronze)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
            }
            .frame(width: 200, height: 200)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.cardBackground)
                    .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: 10)
            )
        }
    }
}

// MARK: - Multi Roll Result (Roll All)
struct MultiRollResultView: View {
    let rolls: [DiceRoll]
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }

            VStack(spacing: 16) {
                Text("Roll All")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.textColor)

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(rolls) { roll in
                            HStack(spacing: 12) {
                                Image(systemName: roll.diceType.iconName)
                                    .font(.system(size: 20))
                                    .foregroundColor(.bronze)
                                    .frame(width: 28)

                                Text(roll.diceType.displayName)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.textColor.opacity(0.7))
                                    .frame(width: 36, alignment: .leading)

                                Text("\(roll.value)")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(.textColor)
                                    .frame(width: 36)

                                Text(roll.meaning)
                                    .font(.system(size: 12))
                                    .foregroundColor(.bronze)
                                    .lineLimit(1)

                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.background.opacity(0.5))
                            )
                        }
                    }
                }
                .frame(maxHeight: 320)
            }
            .padding(20)
            .frame(width: 300)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.cardBackground)
                    .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: 10)
            )
        }
    }
}

#Preview("Single Roll") {
    RollResultView(
        roll: DiceRoll(diceType: .d20, value: 17, meaning: "Seventeen"),
        onDismiss: {}
    )
}

#Preview("Multi Roll") {
    MultiRollResultView(
        rolls: [
            DiceRoll(diceType: .d4, value: 3, meaning: "Three"),
            DiceRoll(diceType: .d6, value: 5, meaning: "Five"),
            DiceRoll(diceType: .d8, value: 7, meaning: "Seven"),
            DiceRoll(diceType: .d10, value: 9, meaning: "Nine"),
            DiceRoll(diceType: .d12, value: 11, meaning: "Eleven"),
            DiceRoll(diceType: .d20, value: 17, meaning: "Seventeen")
        ],
        onDismiss: {}
    )
}
