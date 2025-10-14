//
//  WeeklySummaryCard.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 14/10/2025.
//

import SwiftUI

/// Displays average calories, best day, and total meal count for the week.
struct WeeklySummaryCard: View {
    let averageCalories: Int
    let bestDay: String
    let totalMeals: Int

    var body: some View {
        HStack {
            SummaryItem(title: "Avg Cal", value: "\(averageCalories)")
            SummaryItem(title: "Best Day", value: bestDay)
            SummaryItem(title: "Meals", value: "\(totalMeals)")
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

/// Small text component for each summary metric.
private struct SummaryItem: View {
    let title: String
    let value: String
    var body: some View {
        VStack {
            Text(title).font(.caption).foregroundColor(.secondary)
            Text(value).font(.headline)
        }
        .frame(maxWidth: .infinity)
    }
}
