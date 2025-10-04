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
            if let urlString = food.imageURL, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        Color.gray.opacity(0.2)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.gray)
                            .padding(8)
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.purple.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Text(String(food.foodName.prefix(1)))
                            .font(.headline)
                            .foregroundColor(.purple)
                    )
            }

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
        food: FoodItem(foodName: "Beef", kcal: 20, protein: 0, fat: 0, fibre: 0, carbs: 0, imageURL: "")
    )
}
