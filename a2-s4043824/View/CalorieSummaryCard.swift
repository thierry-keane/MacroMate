//
//  CalorieSummaryCard.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 29/9/2025.
//

import SwiftUI

/// Displays daily calorie progress with circular chart
struct CalorieSummaryCard: View {
    var member: FamilyMember
    var todaysMeals: [Meal]
    
    var body: some View {
        HStack(spacing: 20) {
            CircularProgressView(
                progress: Double(member.dailyCalories(from: todaysMeals)) / Double(member.calorieTarget)
            )
            
            VStack(alignment: .leading, spacing: 6) {
                Text("\(member.dailyCalories(from: todaysMeals)) / \(member.calorieTarget)")
                    .font(.title2)
                Text("Calories")
                
                NavigationLink(destination: Text("Detailed Macros Break Down (to be implemented)")
                    .navigationTitle("Macros Breakdown")) {
                        Text("Go Deeper")
                            .font(.caption)
                            .foregroundColor(.blue)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                }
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
