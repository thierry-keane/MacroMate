//
//  WeeklyBarChart.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 29/9/2025.
//

import SwiftUI

/// A simple animated bar chart showing daily calorie totals (Mon–Sun).
///
/// Each bar represents a day of the week, with the **current day highlighted** in blue.
/// Used in the member dashboard to visualise weekly calorie trends.
struct WeeklyBarChart: View {
    var weeklyData: [Int]
    var maxValue: Double
    private let dayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    
    // Stores the current animated heights for each bar (smooth transitions)
    @State private var animatedValues: [Double] = []  // use Double for smoother scaling
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(alignment: .bottom, spacing: 20) {
                ForEach(0..<min(animatedValues.count, 7), id: \.self) { index in
                    VStack(spacing: 8) {
                        // Label
                        Text("\(Int(animatedValues[index]))")
                            .font(.caption2)
                            .foregroundColor(.gray)
                            .frame(height: 14)
                        
                        // Calculate ratio safely
                        let safeMax = maxValue > 0 ? maxValue : 1
                        let ratio = min(animatedValues[index] / safeMax, 1.0)
                        
                        RoundedRectangle(cornerRadius: 8)
                            .fill(
                                LinearGradient(
                                    colors: index == todayIndex
                                    ? [.blue, .cyan]
                                    : [.blue.opacity(0.75), .blue.opacity(0.45)],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(
                                width: 26,
                                height: max(16, CGFloat(ratio) * 180)
                            )
                            .shadow(color: .blue.opacity(index == todayIndex ? 0.25 : 0.1),
                                    radius: 3, y: 2)
                        
                        // Day label
                        Text(dayLabels[index])
                            .font(.caption)
                            .fontWeight(index == todayIndex ? .semibold : .regular)
                            .foregroundColor(index == todayIndex ? .blue : .primary)
                    }
                    .frame(maxWidth: .infinity)
                    .animation(.easeOut(duration: 0.6).delay(Double(index) * 0.05), value: animatedValues[index])
                }
            }
            .padding(.horizontal, 18)
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, minHeight: 250)
        .background(Color(.systemGray6))
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
        .onAppear {
            // Start from zero heights
            animatedValues = Array(repeating: 0, count: weeklyData.count)
            // Animate to actual data
            withAnimation(.easeOut(duration: 1.0)) {
                animatedValues = weeklyData.map { Double($0) }
            }
        }
    }
    
    /// Returns the index (0–6) for the current weekday (used to highlight today’s bar)
    private var todayIndex: Int {
        let weekday = Calendar.current.component(.weekday, from: Date()) // Sun = 1
        return (weekday + 5) % 7 // Adjust so Monday starts at index 0
    }
}

#Preview {
    WeeklyBarChart(
        weeklyData: [748, 0, 94, 108, 0, 4000, 131],
        maxValue: 2200
    )
    .frame(height: 260)
    .padding()
}
