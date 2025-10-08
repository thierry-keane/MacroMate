//
//  RecipeCard.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 30/8/2025.
//

import SwiftUI


/// Each ``recipe`` card in ``Members_Food``
/// Each ``recipe`` also have it's own ``RecipeDetailsView``
struct RecipeCard: View {
    var recipe: RecipeEntity
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: URL(string: recipe.strMealThumb ?? "")){ phase in
                switch phase{
                case .empty:
                    Color.gray.opacity(0.3) // placeholder
                case .success(let image):
                    image.resizable()
                        .scaledToFit()
                case .failure(_):
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.gray)
                        .padding()
                @unknown default:
                    EmptyView()
                }
            }
            .frame(height: 160)
            .clipped()
            .cornerRadius(12)
                        
            Text(recipe.strMeal ?? "")
                .font(.headline)
            
            Text("\(recipe.strArea ?? "Unknown") • ingredients: \(recipe.strCategory ?? "Misc")")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}
