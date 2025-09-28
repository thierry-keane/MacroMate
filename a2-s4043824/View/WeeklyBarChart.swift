//
//  WeeklyBarChart.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 29/9/2025.
//

import SwiftUI

/// Custom view to display weekly calorie bar chart
struct WeeklyBarChart: View { // weekly chart with dummy data
    var weeklyData: [Int]
    var maxValue: Double
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            ForEach(Array(weeklyData.enumerated()), id: \.offset) { index, value in
                VStack {
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: 20, height: CGFloat(Double(value) / maxValue) * 150)
                    Text("\(Int(value))")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Text(shortDay(for: index))
                        .font(.caption)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 200)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(20)
    }
    
    private func shortDay(for index: Int) -> String {
        let days = ["S", "M", "T", "W", "T", "F", "S"]
        return days[index]
    }
}
