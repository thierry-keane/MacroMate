//
//  MealDetailsView.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 30/8/2025.
//

import SwiftUI


/// Displays detailed nutritional information for a specific ``Meal``.
/// - Shows total calories and macros.
/// - Lists all foods included in the meal with simple visual styling.
struct MealDetailsView: View {
    var meal: Meal
    @Binding var member: FamilyMember   // To allow adding into planner later

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            ScrollView{
                // Macros summary
                VStack(alignment: .leading, spacing: 8) {
                    Text("Calories: \(meal.totalCalories) kcal")
                    Text("Protein: \(meal.totalProtein) g")
                    Text("Carbs: \(meal.totalCarbs) g")
                    Text("Fat: \(meal.totalFat) g")
                    Text("Fibre: \(meal.totalFibre) g")
                }
                .font(.headline)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                Divider()
                
                // Show foods in the meal
                Text("Foods in this meal")
                    .font(.title2)
                    .bold()
                
                ForEach(meal.foods) { food in
                    HStack {
                        Circle()
                            .fill(Color.purple.opacity(0.2))
                            .frame(width: 36, height: 36)
                            .overlay(
                                Text(String(food.foodName.prefix(1)))
                                    .foregroundColor(.purple)
                                    .font(.headline)
                            )
                        
                        VStack(alignment: .leading) {
                            Text(food.foodName).font(.headline)
                            Text("\(food.kcal) kcal").font(.subheadline).foregroundColor(.gray)
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
                
                Spacer()
            }

        }
        .padding()
        .navigationTitle(meal.name ?? meal.mealType.rawValue)
    }
}

