//
//  CalorieSummaryCard.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 29/9/2025.
//

import SwiftUI

/// Displays daily calorie progress with circular chart
/// have ``CalorieSummaryCard`` in it
struct CalorieSummaryCard: View {
    var member: FamilyMember
    var todaysMeals: [Meal]
    
    /// Calculates the user's calorie progress (0–1) for the circular chart.
    private var calorieProgress: Double {
        let consumed = Double(member.dailyCalories(from: todaysMeals))
        let target = Double(member.calorieTarget)
        return min(max(consumed / target, 0), 1) // Clamp between 0–1
    }
    
    var body: some View {
        HStack(spacing: 20) {
            // circular progress
            CircularProgressView(progress: calorieProgress)
            
            VStack(alignment: .leading, spacing: 6) {
                // calorie count
                Text("\(Int(Double(member.dailyCalories(from: todaysMeals)))) / \(member.calorieTarget)")
                    .font(.title2)
                Text("Calories")
            }
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 150)
        .background(Color(.systemGray6))
        .cornerRadius(20)
        .padding(.horizontal)
        .shadow(color: .black.opacity(0.2), radius: 3, x: 0, y: 1)
    }
}
