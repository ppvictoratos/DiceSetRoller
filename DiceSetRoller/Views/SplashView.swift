//
//  SplashView.swift
//  DiceSetRoller
//
//  Created on 2025-12-07
//

import SwiftUI

struct SplashView: View {
    @State private var isAnimating = false
    @State private var showHome = false
    @State private var lineProgress: CGFloat = 0
    @State private var pathPoints: [PathSegment] = []

    var body: some View {
        ZStack {
            if showHome {
                HomeView()
                    .transition(.opacity)
            } else {
                splashContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showHome)
    }

    private var splashContent: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()

            // Animated geometric lines
            GeometryReader { geometry in
                Canvas { context, size in
                    for (index, segment) in pathPoints.enumerated() {
                        let segmentProgress = calculateSegmentProgress(index: index, total: pathPoints.count)
                        guard segmentProgress > 0 else { continue }

                        var path = Path()
                        path.move(to: segment.start)

                        if segmentProgress >= 1 {
                            path.addLine(to: segment.end)
                        } else {
                            let currentX = segment.start.x + (segment.end.x - segment.start.x) * segmentProgress
                            let currentY = segment.start.y + (segment.end.y - segment.start.y) * segmentProgress
                            path.addLine(to: CGPoint(x: currentX, y: currentY))
                        }

                        context.stroke(
                            path,
                            with: .color(segment.color),
                            lineWidth: segment.lineWidth
                        )
                    }
                }
            }
            .ignoresSafeArea()

            // App title fades in at the end
            VStack {
                Text("Dice Set Roller")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.textColor)
                    .opacity(lineProgress > 0.7 ? Double((lineProgress - 0.7) / 0.3) : 0)
            }
        }
        .onAppear {
            generateRandomPaths()
            startAnimation()
        }
    }

    private func calculateSegmentProgress(index: Int, total: Int) -> CGFloat {
        let segmentDuration = 1.0 / CGFloat(total)
        let segmentStart = CGFloat(index) * segmentDuration
        let segmentEnd = segmentStart + segmentDuration

        if lineProgress <= segmentStart {
            return 0
        } else if lineProgress >= segmentEnd {
            return 1
        } else {
            return (lineProgress - segmentStart) / segmentDuration
        }
    }

    private func generateRandomPaths() {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height

        // Generate 3 lines, each with random vertices
        let colors: [Color] = [
            .bronze.opacity(0.8),
            .metal.opacity(0.6),
            .geometricAccent.opacity(0.9)
        ]
        let lineWidths: [CGFloat] = [2.5, 1.5, 1.0]

        for lineIndex in 0..<3 {
            let vertexCount = Int.random(in: 4...7)
            let yBase = screenHeight * CGFloat.random(in: 0.2...0.8)

            var lastPoint = CGPoint(x: -20, y: yBase + CGFloat.random(in: -50...50))

            for i in 0..<vertexCount {
                let nextX: CGFloat
                if i == vertexCount - 1 {
                    nextX = screenWidth + 20
                } else {
                    nextX = (screenWidth / CGFloat(vertexCount - 1)) * CGFloat(i + 1) + CGFloat.random(in: -30...30)
                }

                let nextY = yBase + CGFloat.random(in: -80...80)
                let nextPoint = CGPoint(x: nextX, y: nextY)

                pathPoints.append(PathSegment(
                    start: lastPoint,
                    end: nextPoint,
                    color: colors[lineIndex],
                    lineWidth: lineWidths[lineIndex]
                ))

                lastPoint = nextPoint
            }
        }

        // Shuffle to interleave the lines for visual interest
        pathPoints.shuffle()
    }

    private func startAnimation() {
        withAnimation(.easeInOut(duration: 1.0)) {
            lineProgress = 1.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            showHome = true
        }
    }
}

struct PathSegment {
    let start: CGPoint
    let end: CGPoint
    let color: Color
    let lineWidth: CGFloat
}

#Preview {
    SplashView()
}
