//
//  RecipeDetailsView.swift
//  a1-s4043824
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
    let recipe: Recipe
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 200)
                    .overlay(
                        Image(recipe.imageName)
                            .resizable()
                            .scaledToFill()
                    )
                    .clipped()
                
                Text(recipe.name)
                    .font(.largeTitle)
                    .bold()
                
                Text("Cuisine: \(recipe.cuisine)")
                    .font(.title3)
                
                Text("Ingredients: \(recipe.ingredients)")
                    .font(.body)
                
                Text("Step-by-step instructions coming soon…")
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .navigationTitle("Recipe Details")
    }
}

#Preview{
    RecipeDetailsView(
        recipe: Recipe(name: "Test Recipe", cuisine: "italian", category: "Asian", ingredients: ["Apple", "Tomato"], steps: ["Cook", "Fry", "serve"], imageName: ""))
}
