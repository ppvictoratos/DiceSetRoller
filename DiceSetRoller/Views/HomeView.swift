//
//  HomeView.swift
//  DiceSetRoller
//
//  Created on 2025-12-06
//

import SwiftUI

// MARK: - Geometric Background (rendered to Metal texture via drawingGroup)
struct GeometricBackground: View {
    var body: some View {
        Canvas { context, size in
            let accentColor = Color.geometricAccent

            // Subtle diagonal lines
            for i in stride(from: -size.height, to: size.width + size.height, by: 60) {
                var path = Path()
                path.move(to: CGPoint(x: i, y: 0))
                path.addLine(to: CGPoint(x: i - size.height * 0.5, y: size.height))
                context.stroke(path, with: .color(accentColor.opacity(0.3)), lineWidth: 0.5)
            }

            // Large subtle hexagon in top-right
            let hexCenter = CGPoint(x: size.width * 0.85, y: size.height * 0.15)
            let hexPath = hexagonPath(center: hexCenter, radius: 120)
            context.stroke(hexPath, with: .color(accentColor.opacity(0.4)), lineWidth: 1)

            // Medium diamond in bottom-left
            let diamondCenter = CGPoint(x: size.width * 0.1, y: size.height * 0.75)
            let diamondPath = diamondPath(center: diamondCenter, size: 80)
            context.stroke(diamondPath, with: .color(accentColor.opacity(0.35)), lineWidth: 1)

            // Small triangle cluster near center-bottom
            let triCenter = CGPoint(x: size.width * 0.6, y: size.height * 0.88)
            let triPath = trianglePath(center: triCenter, size: 40)
            context.stroke(triPath, with: .color(accentColor.opacity(0.3)), lineWidth: 0.75)

            // Smaller offset triangle
            let triCenter2 = CGPoint(x: size.width * 0.55, y: size.height * 0.92)
            let triPath2 = trianglePath(center: triCenter2, size: 25)
            context.stroke(triPath2, with: .color(accentColor.opacity(0.25)), lineWidth: 0.5)
        }
        .drawingGroup()
    }

    private func hexagonPath(center: CGPoint, radius: CGFloat) -> Path {
        var path = Path()
        for i in 0..<6 {
            let angle = CGFloat(i) * .pi / 3 - .pi / 6
            let point = CGPoint(
                x: center.x + radius * cos(angle),
                y: center.y + radius * sin(angle)
            )
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }

    private func diamondPath(center: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: center.x, y: center.y - size))
        path.addLine(to: CGPoint(x: center.x + size * 0.6, y: center.y))
        path.addLine(to: CGPoint(x: center.x, y: center.y + size))
        path.addLine(to: CGPoint(x: center.x - size * 0.6, y: center.y))
        path.closeSubpath()
        return path
    }

    private func trianglePath(center: CGPoint, size: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: center.x, y: center.y - size * 0.6))
        path.addLine(to: CGPoint(x: center.x + size * 0.5, y: center.y + size * 0.4))
        path.addLine(to: CGPoint(x: center.x - size * 0.5, y: center.y + size * 0.4))
        path.closeSubpath()
        return path
    }
}

// MARK: - HomeView
struct HomeView: View {
    @StateObject private var diceManager = DiceManager()

    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()

            GeometricBackground()
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Header with title and Roll All button
                HStack {
                    Text("Dice Set Roller")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.textColor)

                    Spacer()

                    Button {
                        diceManager.rollAll()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "dice.fill")
                                .font(.system(size: 14))
                            Text("Roll All")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(.textColor)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.bronze.opacity(0.3))
                        )
                    }
                }
                .padding(.horizontal)

                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(DiceType.allCases) { diceType in
                            DiceView(diceType: diceType, diceManager: diceManager)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
            .padding(.top, 60)

            if diceManager.showRollResult, let roll = diceManager.currentRoll {
                RollResultView(roll: roll, onDismiss: {
                    diceManager.dismissRollResult()
                })
                .transition(.scale.combined(with: .opacity))
            }

            if diceManager.showMultiRollResult {
                MultiRollResultView(rolls: diceManager.currentRolls, onDismiss: {
                    diceManager.dismissMultiRollResult()
                })
                .transition(.scale.combined(with: .opacity))
            }
        }
    }
}

#Preview {
    HomeView()
}
