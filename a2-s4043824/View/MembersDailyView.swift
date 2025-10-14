//
//  MembersDailyView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 14/10/2025.
//

import SwiftUI

/// Displays all daily information for a member (calories, macros, hydration).
/// ### Overview
/// - display daily calorie intake ring chart ``CalorieSummaryCard``
/// - macro intake ring chatr ``MacroRingView``
/// - water tracker via ``WaterTrackerCard``
/// - macro summary ``MacroCard``
struct MembersDailyView: View {
    var member: FamilyMember
    @EnvironmentObject var familyVM: FamilyViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            CalorieSummaryCard(member: member, todaysMeals: familyVM.todaysMeals)
                .padding(.top)
            
            let totalCalories = Double(member.dailyCalories(from: familyVM.todaysMeals))
            let protein = member.dailyProtein(from: familyVM.todaysMeals)
            let carbs = member.dailyCarbs(from: familyVM.todaysMeals)
            let fat = member.dailyFat(from: familyVM.todaysMeals)
            
            let proteinRatio = totalCalories > 0 ? (Double(protein) * 4) / totalCalories : 0
            let carbsRatio = totalCalories > 0 ? (Double(carbs) * 4) / totalCalories : 0
            let fatRatio = totalCalories > 0 ? (Double(fat) * 9) / totalCalories : 0
            
            MacroRingView(
                protein: proteinRatio,
                carbs: carbsRatio,
                fat: fatRatio,
                calories: totalCalories,
                goal: Double(member.calorieTarget)
            )
            .padding(.top, 12)
            
            WaterTrackerCard(member: member)
                .padding(.top)
            
            MacroGridView(member: member, meals: familyVM.todaysMeals)
        }
        .padding(.horizontal)
    }
}
