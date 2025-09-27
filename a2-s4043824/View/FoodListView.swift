//
//  FoodListView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 28/9/2025.
//

import SwiftUI

struct FoodListView: View {
    var searchText: String
    
    private let allFoods: [FoodItem] = [
        FoodItem(foodName: "Eggs", kcal: 70, protein: 6, fat: 5, fibre: 0, carbs: 1),
        FoodItem(foodName: "Banana", kcal: 105, protein: 1, fat: 0, fibre: 3, carbs: 27),
        FoodItem(foodName: "Oats", kcal: 389, protein: 17, fat: 7, fibre: 10, carbs: 66),
        FoodItem(foodName: "Chicken Breast", kcal: 165, protein: 31, fat: 4, fibre: 0, carbs: 0),
        FoodItem(foodName: "White Rice", kcal: 206, protein: 4, fat: 0, fibre: 1, carbs: 45),
        FoodItem(foodName: "Broccoli", kcal: 55, protein: 5, fat: 1, fibre: 5, carbs: 11),
        FoodItem(foodName: "Salmon", kcal: 208, protein: 20, fat: 13, fibre: 0, carbs: 0),
        FoodItem(foodName: "Almonds", kcal: 579, protein: 21, fat: 50, fibre: 12, carbs: 22),
        FoodItem(foodName: "Sweet Potato", kcal: 86, protein: 2, fat: 0, fibre: 3, carbs: 20),
        FoodItem(foodName: "Greek Yogurt", kcal: 59, protein: 10, fat: 0, fibre: 0, carbs: 3),
        FoodItem(foodName: "Avocado", kcal: 160, protein: 2, fat: 15, fibre: 7, carbs: 9)
    ]
    
    var body: some View {
        ForEach(filteredFoods) { food in
            FoodRow(food: food, deleteAction: {})
        }
    }
    
    private var filteredFoods: [FoodItem] {
        allFoods.filter {
            searchText.isEmpty ? true : $0.foodName.lowercased().contains(searchText.lowercased())
        }
    }
    
    // MARK: - Nested Row
    private struct FoodRow: View {
       var food: FoodItem
       var deleteAction: () -> Void
       
       var body: some View {
           NavigationLink(destination: Food_Details(food: food)) {
               HStack {
                   Circle()
                       .fill(Color.purple.opacity(0.2))
                       .frame(width: 50, height: 50)
                       .overlay(
                           Text(String(food.foodName.prefix(1)))
                               .font(.headline)
                               .foregroundColor(.purple)
                       )
                   
                   VStack(alignment: .leading, spacing: 5) {
                       Text(food.foodName)
                           .font(.headline)
                           .foregroundColor(.black)
                       Text("\(Int(food.kcal)) calories")
                           .font(.subheadline)
                           .foregroundColor(.gray)
                   }
                   Spacer()
               }
           }
           .padding(.vertical, 8)
           .padding(.horizontal)
           .background(Color.white)
           .cornerRadius(12)
           .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
       }
    }
}
