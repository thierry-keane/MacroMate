//
//  MealSection.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 9/10/2025.
//

import SwiftUI

struct MealSection: View {
    var type: MealType
    var member: FamilyMember
    var meal: Meal?
    var onAddFood: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Text(type.rawValue)
                    .font(.title2)
                    .bold()
                Spacer()
                Text("\(meal?.totalCalories ?? 0) kcal")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 14)
            
            // Foods
            if let foods = meal?.foods, !foods.isEmpty {
                ForEach(foods) { food in
                    FoodRow(food: food, showDelete: true) {
                        // TODO: delete food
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
    }
}
