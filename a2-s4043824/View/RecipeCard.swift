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
    var recipe: Recipe
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(height: 120)
                .overlay(
                    Image(recipe.imageName)
                        .resizable()
                        .scaledToFill()
                )
                .clipped()
                .cornerRadius(12)
            
            Text(recipe.name)
                .font(.headline)
            
            Text("\(recipe.cuisine) • ingredients: \(recipe.ingredients)")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}
