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

// MARK: - Subcomponents

/// Toggle between "Daily" and "Weekly"
struct TabSelector: View {
    @Binding var selectedTab: String
    let tabs: [String]
    
    var body: some View {
        HStack {
            ForEach(tabs, id: \.self) { tab in
                Button(action: { selectedTab = tab }) {
                    Text(tab)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .frame(maxHeight: 35)
                        .foregroundColor(selectedTab == tab ? .white : .black)
                        .background(selectedTab == tab ? Color.blue : Color.clear)
                        .cornerRadius(20)
                }
            }
        }
        .padding(6)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(25)
        .padding(.horizontal)
        .shadow(color: .black.opacity(0.2), radius: 3, x: 0, y: 1)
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
    let tabs = ["Daily", "Weekly"]
    
    @Binding var member: FamilyMember
    
    var body: some View {
        VStack {
            Spacer()
            
            TabSelector(selectedTab: $selectedTab, tabs: tabs)
            
            ScrollView {
                let todaysMeals = familyVM.getMeals(for: member.id ?? "")
                let weeklyCalories = [1000, 1200, 1500, 2000, 1800, 2200, 1900] // TODO: compute properly
                
                if selectedTab == "Daily" {
                    CalorieSummaryCard(member: member, todaysMeals: todaysMeals)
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
                
                // Macros overview
                VStack(spacing: 20) {
                    HStack(spacing: 16) {
                        MacroCard(name: "Protein", current: member.dailyProtein(from: todaysMeals), target: member.proteinTarget, c: .red)
                        MacroCard(name: "Carbs", current: member.dailyCarbs(from: todaysMeals), target: member.carbsTarget, c: .yellow)
                    }
                    HStack(spacing: 16) {
                        MacroCard(name: "Fat", current: member.dailyFat(from: todaysMeals), target: member.fatTarget, c: .orange)
                        MacroCard(name: "Fibre", current: member.dailyFibre(from: todaysMeals), target: member.fibreTarget, c: .green)
                    }
                }
                .padding()
            }
        }
        .padding(.top, -25)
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
