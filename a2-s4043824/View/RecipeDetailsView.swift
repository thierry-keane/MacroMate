//
//  RecipeDetailsView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 30/8/2025.
//
import SwiftUI


/// Displaying ``recipe`` detailed view
/// ### Overview
/// - recipe image
/// - Ingredients
/// - Steps & Directions
struct RecipeDetailsView: View {
    let recipe: RecipeEntity
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 200)
                    .overlay(
                        Image(recipe.strMealThumb ?? "")
                            .resizable()
                            .scaledToFill()
                    )
                    .clipped()
                
                Text(recipe.strMeal ?? "")
                    .font(.largeTitle)
                    .bold()
                
                Text("Cuisine: \(recipe.strArea ?? "")")
                    .font(.title3)
                
                Text("Category: \(recipe.strCategory ?? "")")
                    .font(.body)
                
                Text("Step: \(recipe.strInstructions ?? "")")
                    .font(.body)
            }
            .padding()
        }
        .navigationTitle("Recipe Details")
    }
}

#Preview{
    RecipeDetailsView(
        recipe: RecipeEntity(idMeal: "12", strMeal: "Chinese Food", strArea: "Chinese", strCategory: "Noodles", strInstructions: "Cook, stir, fry", strMealThumb: "")
        )
}
