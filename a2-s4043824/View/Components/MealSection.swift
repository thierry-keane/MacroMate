//
//  MealSection.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 9/10/2025.
//

import SwiftUI

/// Displays one meal section (like Breakfast, Lunch, Dinner) for a member’s daily planner ``Members_Planner``.
/// Shows foods inside that meal and allows adding or deleting foods.
struct MealSection: View {
    var type: MealType
    var member: FamilyMember
    var meal: Meal?
    var onAddFood: () -> Void
    var onMealUpdated: () -> Void   
    
    @EnvironmentObject private var familyVM: FamilyViewModel
    @State private var localFoods: [FoodItem] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Text(type.rawValue)
                    .font(.title2)
                    .bold()
                Spacer()
                // total calories in each meal
                Text("\(meal?.totalCalories ?? 0) kcal")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 14)
            
            // Foods
            if let foods = meal?.foods, !foods.isEmpty {
                ForEach(foods) { food in
                    NavigationLink(destination: Food_Details(food: food)){
                        FoodRow(food: food, showDelete: true) {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                deleteFood(food)
                            }
                        }
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 8)
            } 

            // Add new food button
            Button(action: onAddFood) {
                HStack {
                    Image(systemName: "plus")
                        .foregroundColor(.blue)
                    Text("Add new food")
                        .font(.headline)
                        .foregroundColor(.blue)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
            }
            .padding(.horizontal, 8)
        }
        .padding(.vertical, 8)
        .onAppear {
            localFoods = meal?.foods ?? []
        }
    }
    
    // MARK: Delete Food Logic
    private func deleteFood(_ food: FoodItem) {
        guard let date = meal?.date else { return }
        Task {
            await familyVM.removeFoodFromPlanner(
                for: member,
                mealType: type,
                date: date,
                food: food
            )
        // Immediately remove from local state so UI feels instant
            localFoods.removeAll { $0.id == food.id }
            
            onMealUpdated()
        }
    }
}
