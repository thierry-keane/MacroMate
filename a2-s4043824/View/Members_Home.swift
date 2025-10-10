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
    @Binding var member: FamilyMember
    @State private var selectedTab = "Daily"
    @State private var weeklyMacros: (protein: Int, carbs: Int, fat: Int, fibre: Int)? = nil
    
    var body: some View {
        VStack {
            Spacer()
            
            // Tab selector
            TabSelector(tabs: ["Daily", "Weekly"], selectedTab: $selectedTab)
            
            ScrollView {
                if familyVM.isLoading {
                    ProgressView("Loading data...")
                        .padding(.top, 30)
                } else {
                    if selectedTab == "Daily" {
                        dailySection
                    } else {
                        weeklySection
                    }
                }
            }
        }
        .padding(.top, -25)
        .task {
            await loadData()
        }
        .onChange(of: selectedTab) { _ in
            Task { await loadData() }
        }
    }
    
    // MARK: - Subviews
    
    private var dailySection: some View {
        VStack(spacing: 20) {
            CalorieSummaryCard(
                member: member,
                todaysMeals: familyVM.todaysMeals
            )
            .padding(.top)
            
            WaterTrackerCard(member: member)
                .padding(.top)
            
            macroCards(for: familyVM.todaysMeals)
        }
        .padding(.horizontal)
    }
    
    // MARK: - Weekly Section
    private var weeklySection: some View {
        VStack(spacing: 14) {
            WeeklyBarChart(
                weeklyData: familyVM.weeklyCalories,
                maxValue: Double(member.calorieTarget)
            )
            .frame(height: 230)
            .padding(.top, 10)

            if let macros = weeklyMacros {
                VStack(spacing: 20) {
                    HStack(spacing: 16) {
                       MacroCard(name: "Protein", current: macros.protein, target: member.proteinTarget * 7, c: .red)
                       MacroCard(name: "Carbs", current: macros.carbs, target: member.carbsTarget * 7, c: .yellow)
                    }
                    HStack(spacing: 16) {
                       MacroCard(name: "Fat", current: macros.fat, target: member.fatTarget * 7, c: .orange)
                       MacroCard(name: "Fibre", current: macros.fibre, target: member.fibreTarget * 7, c: .green)
                    }
                }
                .padding(.top, 10)
            } else {
                ProgressView("Loading macros...")
            }
        }
        .padding(.horizontal)
    }
       
    
    private func macroCards(for meals: [Meal]) -> some View {
        VStack(spacing: 20) {
            HStack(spacing: 16) {
                MacroCard(
                    name: "Protein",
                    current: member.dailyProtein(from: meals),
                    target: member.proteinTarget,
                    c: .red
                )
                MacroCard(
                    name: "Carbs",
                    current: member.dailyCarbs(from: meals),
                    target: member.carbsTarget,
                    c: .yellow
                )
            }
            HStack(spacing: 16) {
                MacroCard(
                    name: "Fat",
                    current: member.dailyFat(from: meals),
                    target: member.fatTarget,
                    c: .orange
                )
                MacroCard(
                    name: "Fibre",
                    current: member.dailyFibre(from: meals),
                    target: member.fibreTarget,
                    c: .green
                )
            }
        }
        .padding()
    }
    
    // MARK: - Logic delegation
    private func loadData() async {
        guard let id = member.id else { return }
        if selectedTab == "Daily" {
            await familyVM.loadTodaysMeals(for: id)
        } else {
            await familyVM.loadWeeklyCalories(for: id)
            weeklyMacros = await familyVM.loadWeeklyMacros(for: id)
        }
    }
}


// MARK: - Preview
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
