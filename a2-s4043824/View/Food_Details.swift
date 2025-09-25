//
//  Food_Details.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 29/8/2025.
//

import SwiftUI

/// View page that displays each food details
struct Food_Details: View {
    let food: FoodItem
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        HStack{
            Circle()
                .fill(Color.gray.opacity(0.3))
                .frame(width:120, height: 120)
                .overlay(
                    Image(food.imageName ?? "")
                        .resizable()
                        .scaledToFill()
                )
                .clipped()
            VStack(alignment: .leading, spacing: 10){
                Text("Nutrition Facts per 100g")
                Text("Calorie: \(food.kcal) kcal")
                Text("Protein: \(food.protein) g")
                Text("Fat: \(food.fat)g")
                Text("Carbs: \(food.carbs)g")
                Text("Fibre \(food.fibre)g")
            }
        }
        .font(.headline)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .navigationBarBackButtonHidden(true)
        .navigationTitle(food.foodName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar{
            ToolbarItem(placement: .navigationBarLeading){
                Button(action: {
                    dismiss()
                }){
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.black)
                }
            }
        }
    }
}

#Preview{
    Food_Details(
        food: FoodItem(foodName: "Beef", kcal: 20)
    )
}
