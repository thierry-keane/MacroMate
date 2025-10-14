//
//  MealListView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 28/9/2025.
//

import SwiftUI

/// Displays a list of saved meals for a given member.
/// - Supports two modes:
///   1. **Normal mode:** view and delete meals.
///   2. **Selection mode:** tap to select a meal (for adding to planner).
struct MealListView: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    @Binding var member: FamilyMember
    var meals: [Meal]
    var searchText: String
    var onSelect: ((Meal) -> Void)? = nil   // nil = normal mode, non-nil = selection mode
    
    var body: some View {
        VStack(spacing: 16) {
            ForEach(filteredMeals) { meal in
                // Selection mode for adding template meal
                if let onSelect = onSelect {
                    Button(action: {
                        onSelect(meal)
                    }) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(meal.name ?? meal.mealType.rawValue)
                                    .font(.headline)
                                Spacer()
                                Text("\(meal.totalCalories) kcal")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            
                            Text(meal.foods.map { $0.foodName }.joined(separator: " + "))
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
                    }
                    .buttonStyle(.plain)
                    
                } else {
                    // Default mode with navigation + delete
                    HStack {
                        NavigationLink(destination: MealDetailsView(meal: meal, member: $member)) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(meal.name ?? meal.mealType.rawValue)
                                    .font(.headline)
                                
                                Text(meal.foods.map { $0.foodName }.joined(separator: " + "))
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                        }
                        .buttonStyle(.plain)
                        
                        Spacer()
                        
                        Button(role: .destructive) {
                            Task {
                                await familyVM.deleteMeal(meal)
                            }
                        } label: {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                                .padding(10)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
                }
            }
        }
        .onAppear{
            Task.detached{ // refresh whenever apperar
                await familyVM.refreshMeals(for: member.id ?? "")
            }
        }
    }
    
    /// Filters meals by search text (case-insensitive).
    private var filteredMeals: [Meal] {
        meals.filter {
            searchText.isEmpty ? true :
            ($0.name?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }
}
