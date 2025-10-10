//
//  Members_Home.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 28/8/2025.
//

import SwiftUI

struct MacroCard: View { // each card view
    var name: String
    var current: Int
    var target: Int
    var c: Color
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(name)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
            
            Text("\(current) / \(target)g")
                .font(.system(size: 18, weight: .medium))
                .frame(maxWidth: .infinity, alignment: .center)
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
        .frame(minHeight: 120)
        .background(c)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
    }
}

// MARK: - Main Members_Home
/// Each ``FamilyMember``'s home page, displaying overall summary of calorie intake.
///  ### Overview
///  - Daily circle chart of calorie ``CircularProgressView``
///  - Daily intake of macros
///  - Weekly bar graphs of calorie intake ``WeeklyBarChart``
///  - weekly intake of macros
struct Members_Home: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    @State private var selectedTab = "Daily"
    @State private var todaysMeals: [Meal] = []   // store fetched meals
    @State private var weeklyCalories: [Int] = Array(repeating: 0, count: 7)
    @Binding var member: FamilyMember
    @State private var isLoading = false
    
    var body: some View {
        VStack {
            Spacer()
            
            TabSelector(tabs: ["Daily", "Weekly"], selectedTab: $selectedTab)
            
            ScrollView {
                if isLoading {
                    ProgressView("Loading meals...")
                        .padding(.top, 30)
                } else {
                    // Daily / Weekly toggle
                    if selectedTab == "Daily" {
                        CalorieSummaryCard(
                            member: member,
                            todaysMeals: todaysMeals
                        )
                        .padding(.top)
                        
                        WaterTrackerCard(member: member)
                            .padding(.top)
                    } else {
                        WeeklyBarChart(
                            weeklyData: weeklyCalories,
                            maxValue: Double(member.calorieTarget)
                        )
                        .padding()
                    }
                    
                    // 🔹 Macros summary
                    VStack(spacing: 20) {
                        HStack(spacing: 16) {
                            MacroCard(name: "Protein",
                                      current: member.dailyProtein(from: todaysMeals),
                                      target: member.proteinTarget, c: .red)
                            MacroCard(name: "Carbs",
                                      current: member.dailyCarbs(from: todaysMeals),
                                      target: member.carbsTarget, c: .yellow)
                        }
                        HStack(spacing: 16) {
                            MacroCard(name: "Fat",
                                      current: member.dailyFat(from: todaysMeals),
                                      target: member.fatTarget, c: .orange)
                            MacroCard(name: "Fibre",
                                      current: member.dailyFibre(from: todaysMeals),
                                      target: member.fibreTarget, c: .green)
                        }
                    }
                    .padding()
                }
            }
        }
        .padding(.top, -25)
        .task {
            await loadTodaysMeals()
            await loadWeeklyCalories()
        }
        .onChange(of: selectedTab) { newTab in
        if newTab == "Weekly" {
            Task { await loadWeeklyCalories() }
        } else {
            Task { await loadTodaysMeals() }
        }
        }
    }
    
    // MARK: - Firestore Fetch
    @MainActor
    private func loadTodaysMeals() async {
        guard let memberId = member.id else { return }
        isLoading = true
        todaysMeals = await familyVM.loadTodaysMeals(for: memberId)
        isLoading = false
    }
    
    @MainActor
    private func loadWeeklyCalories() async {
        guard let memberId = member.id else { return }
        isLoading = true
        weeklyCalories = await familyVM.fetchWeeklyCalories(for: memberId)
        isLoading = false
    }
}

#Preview {
    Members_Home(
        member: .constant(FamilyMember(
            accountId: "123",
            firstName: "John",
            lastName: "Doe",
            height: 180,
            weight: 75,
            gender: .Male,
            birthDate: Date()
        ))
    )
    .environmentObject(FamilyViewModel())
}
