//
//  Untitled.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 14/10/2025.
//

import SwiftUI

/// Displays all weekly information for a member (calories & macros).
/// ### Overview
/// - display weekly calorie intake  ``WeeklyBarChart``
/// - macro summary ``MacroCard``
struct MembersWeeklyView: View {
    var member: FamilyMember
    @EnvironmentObject var familyVM: FamilyViewModel
    /// weekly macros
    @Binding var weeklyMacros: (protein: Int, carbs: Int, fat: Int, fibre: Int)?
    
    var body: some View {
        VStack(spacing: 14) {
            
            WeeklySummaryCard(
                averageCalories: familyVM.weeklyCalories.reduce(0,+) / 7,
                bestDay: bestCalorieDay(),
                totalMeals: familyVM.todaysMeals.count
            )
            
            WeeklyBarChart(
                weeklyData: familyVM.weeklyCalories,
                maxValue: Double(member.calorieTarget)
            )
            .frame(height: 230)
            .padding(.top, 10)
            
            if let macros = weeklyMacros {
                MacroGridView(
                    member: member,
                    macros: macros,
                    isWeekly: true
                )
            } else {
                ProgressView("Loading macros...")
            }
        }
        .padding(.horizontal)
    }
    
    /// Returns which weekday had the most calories
    private func bestCalorieDay() -> String {
        let days = ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"]
        if let maxIndex = familyVM.weeklyCalories.firstIndex(of: familyVM.weeklyCalories.max() ?? 0) {
            return days[maxIndex]
        }
        return "-"
    }
}
