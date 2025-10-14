//
//  Members_Home.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 28/8/2025.
//

import SwiftUI

// MARK: - Main Members_Home
/// Each ``FamilyMember``'s home page, displaying overall summary of calorie intake.
///  ### Overview
///  - Daily circle chart of calorie ``CircularProgressView``
///  - Daily intake of macros
///  - Weekly bar graphs of calorie intake ``WeeklyBarChart``
///  - weekly intake of macros
//
//  MembersHomeView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 28/8/2025.
//

import SwiftUI

/// Main dashboard for each FamilyMember — toggles between Daily and Weekly summaries.
struct Members_Home: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    @Binding var member: FamilyMember
    @State private var selectedTab = "Daily"
    @State private var weeklyMacros: (protein: Int, carbs: Int, fat: Int, fibre: Int)? = nil
    
    var body: some View {
        VStack {
            TabSelector(tabs: ["Daily", "Weekly"], selectedTab: $selectedTab)
            
            ScrollView {
                if familyVM.isLoading {
                    ProgressView("Loading data...")
                        .padding(.top, 30)
                } else {
                    if selectedTab == "Daily" {
                        MembersDailyView(member: member)
                    } else {
                        MembersWeeklyView(member: member, weeklyMacros: $weeklyMacros)
                    }
                }
            }
        }
        .padding(.top, -15)
        .task { await loadData() }
        .onChange(of: selectedTab) { _ in Task { await loadData() } }
    }
    
    /// Handles data fetching when switching tabs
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
