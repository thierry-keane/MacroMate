//
//  WaterTrackerCard.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 29/9/2025.
//

import SwiftUI

/// A visual and interactive card that lets users **track daily water intake**.
///
/// - Displays progress (0–10 cups)
/// - Supports **long press + drag gesture** to adjust water intake interactively
/// - Syncs with ``FamilyViewModel`` and saves progress
struct WaterTrackerCard: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    var member: FamilyMember
    
    @State private var isPressed = false          // Toggles when user long-presses the card
    @State private var dragOffset: CGFloat = 0    // Tracks drag movement for animation
    @State private var hydrationLevel: Double = 0 // Current number of cups (0–10)
    @State private var showChange = false         // Controls feedback label visibility
    @State private var changeText = ""            // Displays temporary text when changing
    
    // Gets the saved hydration value for this member
    private var currentLevel: Double {
        Double(familyVM.waterIntake[member.id ?? ""] ?? 0)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            
            // MARK: Header
            HStack {
                Image(systemName: "drop.fill")
                    .foregroundColor(.blue)
                Text("Hydration Tracker")
                    .font(.headline)
                Spacer()
                Text(String(format: "%.1f / 10 cups", hydrationLevel))
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 20)
            
            // MARK: Progress Bar
            ZStack {
                ProgressView(value: hydrationLevel, total: 10)
                    .tint(.blue)
                    .scaleEffect(x: 1, y: 2)
                    .padding(.horizontal, 25)
                    .animation(.spring(response: 0.25, dampingFraction: 0.8), value: hydrationLevel)
                    .shadow(color: .blue.opacity(0.1), radius: 1, y: 1)
            }
            
            // MARK: Message
            Text(feedbackText)
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.top, 4)
            
            Text("Hold to edit!")
                .font(.caption2)
                .foregroundColor(.gray)
                .padding(.bottom, 4)
        }
        .padding(.vertical, 14)
        .background(Color(.systemGray6))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
        .scaleEffect(isPressed ? 1.03 : 1.0)
        .offset(x: dragOffset)
        .gesture(customGesture)
        .onAppear {
            familyVM.resetHydrationIfNeeded()
            if let id = member.id {
                // Load saved hydration data from UserDefaults
                let saved = UserDefaults.standard.integer(forKey: "hydration_\(id)")
                familyVM.waterIntake[id] = saved
                hydrationLevel = Double(saved)
            }
        }
        .padding(.horizontal)
    }
    
    /// A combo gesture: Long press to activate then drag horizontally to increase/decrease water level.
    private var customGesture: some Gesture {
        LongPressGesture(minimumDuration: 0.35)
            .onEnded { _ in
                UIImpactFeedbackGenerator(style: .medium).impactOccurred() // vibration
                withAnimation(.spring()) { isPressed = true }
            }
            .sequenced(before: DragGesture()
                .onChanged { value in
                    // Convert horizontal drag distance into hydration adjustment (scaled to 0–10 cups)
                    let change = value.translation.width / 300.0
                    hydrationLevel = min(max(0, currentLevel + change * 10), 10)
                }
                .onEnded { _ in
                    withAnimation(.spring()) {
                        isPressed = false
                        dragOffset = 0
                        showChange = false
                    }
                    // Save final value after dragging ends
                    let rounded = Int(hydrationLevel.rounded())
                    if let id = member.id {
                        familyVM.waterIntake[id] = rounded
                        UserDefaults.standard.set(rounded, forKey: "hydration_\(id)") // ✅ persist locally
                    }
                    hydrationLevel = Double(rounded)
                }
            )
    }
    
    // Text feedback
    /// Returns a motivational message based on hydration level
    private var feedbackText: String {
        switch hydrationLevel {
        case 0: return "Start hydrating!"
        case 1...4: return "Keep it up 💧"
        case 5...8: return "You're doing great!"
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
