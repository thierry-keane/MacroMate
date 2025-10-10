//
//  Members_Planner.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 29/8/2025.
//

import SwiftUI

/// Members planner page, main page for each members to log food.
/// ###Overview
/// - Date Selector
/// - Add meal button
struct Members_Planner: View {
    @EnvironmentObject private var familyVM: FamilyViewModel
    @EnvironmentObject private var foodVM: FoodViewModel
    @Binding var member: FamilyMember
    
    @State private var selectedDateIndex = 7
    @State private var meals: [Meal] = []
    @State private var showAddFoodSheet = false
    @State private var selectedMealType: MealType? = nil
    
    private let days: [Date] = {
        let calendar = Calendar.current
        let today = Date()
        // Generate from 7 days ago to 14 days ahead
        return (-7...14).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }()

    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 20) {
            // Date selector
            MembersPlannerHeader(
                days: days,
                selectedDateIndex: $selectedDateIndex
            )
            
            // Meal sections
            ScrollView {
                VStack(spacing: 18) {
                    ForEach(MealType.allCases, id: \.self) { type in
                        MealSection(
                            type: type,
                            member: member,
                            meal: meals.first { $0.mealType == type && $0.memberId == member.id },
                            onAddFood: {
                                selectedMealType = type
                                showAddFoodSheet = true
                            },
                            onMealUpdated: {
                                Task{
                                    await loadMealsForSelectedDate()
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
        .sheet(isPresented: $showAddFoodSheet, onDismiss: {
            Task { await loadMealsForSelectedDate() }
        }) {
            if let mealType = selectedMealType {
                AddFoodToPlannerView(
                    member: $member,
                    mealType: mealType,
                    date: days[selectedDateIndex]
                )
                .environmentObject(familyVM)
                .environmentObject(foodVM)
            }
        }
        .task { await loadMealsForSelectedDate() }
        .onChange(of: selectedDateIndex) { _ in
            Task { await loadMealsForSelectedDate() }
        }
        .padding(.top, -25)
    }
    
    // MARK: - Data
    @MainActor
    func loadMealsForSelectedDate() async {
        guard let memberId = member.id else { return }
        let selectedDate = days[selectedDateIndex]
        meals = await familyVM.fetchMeals(for: memberId, on: selectedDate)
    }
}


#Preview {
    Members_Planner(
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
    .environmentObject(FoodViewModel())
}
