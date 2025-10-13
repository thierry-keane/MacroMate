//
//  MacroCard.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 13/10/2025.
//

import SwiftUI

/// Displays a macro nutrient card with interactive "peek" gesture.
/// Gesture: Long press → Drag up to reveal extra info.
struct MacroCard: View {
    var name: String
    var current: Int
    var target: Int
    var c: Color
    var iconName: String

    @State private var isPressed = false
    @State private var dragOffset: CGFloat = 0

    // MARK: - Combined Gesture (Long press → Drag)
    var gesture: some Gesture {
        LongPressGesture(minimumDuration: 0.3)
            .onEnded { _ in
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    isPressed = true
                }
                // 👇 Auto reset if user doesn't drag
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    if dragOffset == 0 {
                        withAnimation(.spring()) { isPressed = false }
                    }
                }
            }
            .sequenced(before: DragGesture(minimumDistance: 10)
                .onChanged { value in
                    dragOffset = min(80, max(0, value.translation.height * -1))
                }
                .onEnded { _ in
                    withAnimation(.spring()) {
                        isPressed = false
                        dragOffset = 0
                    }
                }
            )
    }

    var body: some View {
        ZStack(alignment: .top) {
            // MARK: - Main Card
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: iconName)
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.9))
                    Text(name)
                        .font(.headline)
                        .foregroundColor(.white)
                }

                ProgressView(value: Double(current), total: Double(target))
                    .tint(.white)
                    .scaleEffect(x: 1, y: 1.4)
                    .padding(.vertical, 4)

                Text("\(current) / \(target)g")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding()
            .frame(maxWidth: .infinity, minHeight: 120)
            .background(
                LinearGradient(colors: [c.opacity(0.9), c.opacity(0.7)],
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)
            )
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.25), radius: 4, x: 0, y: 2)
            .scaleEffect(isPressed ? 1.05 : 1.0)
            .offset(y: -dragOffset / 3)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)

            // MARK: - Peek Overlay (appears when dragged up)
            if dragOffset > 30 {
                VStack(spacing: 6) {
                    Text("Top Sources")
                        .font(.caption)
                        .bold()
                        .foregroundColor(.white.opacity(0.9))

                    Text(peekText)
                        .font(.caption2)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.8))
                        .frame(maxWidth: .infinity)
                }
                .padding(8)
                .background(Color.black.opacity(0.25))
                .cornerRadius(10)
                .transition(.opacity)
                .offset(y: -100)
            }
        }
        .gesture(gesture)
    }

    // MARK: - Peek Info
    private var peekText: String {
        switch name {
        case "Protein": return "Chicken, Eggs, Lentils"
        case "Carbs": return "Rice, Bread, Pasta"
        case "Fat": return "Avocado, Nuts, Olive Oil"
        case "Fibre": return "Broccoli, Oats, Beans"
        default: return "Nutrient breakdown unavailable"
        }
    }
}

#Preview {
    MacroCard(name: "Protein", current: 80, target: 120, c: .red, iconName: "fork.knife.circle.fill")
        .padding()
        .background(Color(.systemGroupedBackground))
}
