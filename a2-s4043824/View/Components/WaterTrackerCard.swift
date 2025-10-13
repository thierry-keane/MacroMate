//
//  WaterTrackerCard.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 13/10/2025.
//

import SwiftUI

/// Displays a daily hydration tracker with interactive gestures.
/// - Tap: adds 1 cup (max 10)
/// - Hold: subtracts 1 cup
/// - Resets daily
struct WaterTrackerCard: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    var member: FamilyMember

    @State private var isPressed = false

    private var currentLevel: Int {
        familyVM.waterIntake[member.id ?? ""] ?? 0
    }

    var body: some View {
        VStack(spacing: 14) {
            // MARK: - Header
            HStack {
                Label("Hydration", systemImage: "drop.fill")
                    .font(.headline)
                    .foregroundColor(.blue)
                Spacer()
                Text("\(currentLevel)/10 cups")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)

            // MARK: - Progress Bar
            VStack(spacing: 8) {
                ProgressView(value: Double(currentLevel), total: 10)
                    .tint(.blue)
                    .scaleEffect(x: 1, y: 2, anchor: .center)
                    .animation(.easeInOut(duration: 0.4), value: currentLevel)
                    .padding(.horizontal, 24)
                    .shadow(color: .blue.opacity(0.15), radius: 2, y: 1)

                Text(progressMessage)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // MARK: - Gesture Hint
            Text("Tap to add • Hold to subtract")
                .font(.caption2)
                .foregroundColor(.gray)
                .padding(.top, 4)
        }
        .padding(.vertical, 16)
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .onTapGesture {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                familyVM.incrementWater(for: member)
                isPressed = true
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                isPressed = false
            }
        }
        .onLongPressGesture(minimumDuration: 0.2) {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                familyVM.decrementWater(for: member)
                isPressed = true
            }
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                isPressed = false
            }
        }
        .onAppear {
            familyVM.resetHydrationIfNeeded()
        }
        .padding(.horizontal)
    }

    // MARK: - Computed Feedback Text
    private var progressMessage: String {
        switch currentLevel {
        case 0: return "Start hydrating!"
        case 1...4: return "Keep it up 💧"
        case 5...8: return "You're doing great! 💦"
        case 9...10: return "Fully hydrated 🌊"
        default: return ""
        }
    }
}

#Preview {
    WaterTrackerCard(member: FamilyMember(
        accountId: "123",
        firstName: "John",
        lastName: "Doe",
        height: 180,
        weight: 75,
        gender: .Male,
        birthDate: Date()
    ))
    .environmentObject(FamilyViewModel())
    .padding()
}
