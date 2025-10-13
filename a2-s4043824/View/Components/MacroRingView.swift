//
//  MacroRingView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 14/10/2025.
//

import SwiftUI

/// A custom circular progress ring that visualises macronutrient balance.
/// - Note: This reusable component uses Canvas drawing for smooth arcs and gradient rings.
/// - Designed for portfolio-level polish and UX excellence.
///
/// Example:
/// ```swift
/// MacroRingView(
///     protein: 0.7,
///     carbs: 0.5,
///     fat: 0.3,
///     calories: 1500,
///     goal: 2000
/// )
/// ```
///
struct MacroRingView: View {
    
    // ratio for each macros
    var protein: Double // protein ratio
    var carbs: Double
    var fat: Double
    var calories: Double
    var goal: Double

    // Controls the animation trigger
    @State private var animate = false

    var body: some View {
        ZStack {
            // MARK: - Base background rings
            Circle()
                .stroke(Color.gray.opacity(0.15), lineWidth: 25)

            // MARK: - Protein Ring
            RingArc(progress: animate ? protein : 0.0,
                    color: LinearGradient(colors: [.pink, .red],
                                          startPoint: .topLeading,
                                          endPoint: .bottomTrailing),
                    lineWidth: 25,
                    rotation: -90)

            // MARK: - Carbs Ring
            RingArc(progress: animate ? carbs : 0.0,
                    color: LinearGradient(colors: [.yellow, .orange],
                                          startPoint: .top,
                                          endPoint: .bottom),
                    lineWidth: 18,
                    rotation: -90)

            // MARK: - Fat Ring
            RingArc(progress: animate ? fat : 0.0,
                    color: LinearGradient(colors: [.green, .mint],
                                          startPoint: .top,
                                          endPoint: .bottom),
                    lineWidth: 12,
                    rotation: -90)

            // MARK: - Central Label
            VStack(spacing: 4) {
                Text("\(Int(calories)) / \(Int(goal))")
                    .font(.title3.bold())
                Text("Calories")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(width: 180, height: 180)
        .onAppear {
            //animate when appear
            withAnimation(.easeOut(duration: 1.2)) {
                animate = true
            }
        }
        .accessibilityLabel("Macronutrient progress ring")
        .accessibilityValue("Protein \(Int(protein*100))%, Carbs \(Int(carbs*100))%, Fat \(Int(fat*100))%")
    }
}

/// Subview responsible for drawing an individual animated ring using Canvas.
private struct RingArc: View {
    var progress: Double
    var color: LinearGradient
    var lineWidth: CGFloat
    var rotation: Double

    var body: some View {
        Circle()
            .trim(from: 0, to: progress)
            .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            .rotationEffect(.degrees(rotation))
            .animation(.easeOut(duration: 1.0), value: progress)
    }
}

#Preview {
    MacroRingView(
        protein: 0.6,
        carbs: 0.8,
        fat: 0.4,
        calories: 1543,
        goal: 2000
    )
}
