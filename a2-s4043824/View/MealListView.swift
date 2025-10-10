//
//  MealListView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 28/9/2025.
//

import SwiftUI

struct MealListView: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    @Binding var member: FamilyMember
    var meals: [Meal]
    var searchText: String
    
    var body: some View {
        VStack(spacing: 16) {
            ForEach(filteredMeals) { meal in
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
                    .buttonStyle(PlainButtonStyle())
                    
                    Spacer()
                    
                    Button(action: {
                        Task{
                            await familyVM.deleteMeal(meal)
                        }
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.gray)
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
    
    private var filteredMeals: [Meal] {
        meals.filter {
            searchText.isEmpty ? true :
            ($0.name?.lowercased().contains(searchText.lowercased()) ?? false)
        }
    }
}
