//
//  RecipeListView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 28/9/2025.
//

import SwiftUI
import SwiftData

struct RecipeListView: View {
    @Environment(\.modelContext) private var context
    @StateObject private var recipeVM = RecipeViewModel()
    
    @Query private var recipes: [RecipeEntity]
    var searchText: String
    
    var body: some View {
        VStack {
            if recipeVM.isLoading {
                ProgressView("Loading recipes...")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else if let error = recipeVM.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .padding()
            } else {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ],
                    spacing: 16
                ) {
                    ForEach(filteredRecipes) { recipe in
                        NavigationLink(destination: RecipeDetailsView(recipe: recipe)) {
                            RecipeCard(recipe: recipe)
                                .frame(height: 280) // uniform height
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .task {
            if recipes.isEmpty {
                await recipeVM.loadRecipes(context: context)
            }
        }
    }
    
    private var filteredRecipes: [RecipeEntity] {
        recipes.filter { recipe in
            searchText.isEmpty ||
            (recipe.strMeal?.lowercased().contains(searchText.lowercased()) ?? false) ||
            (recipe.strArea?.lowercased().contains(searchText.lowercased()) ?? false) ||
            (recipe.strCategory?.lowercased().contains(searchText.lowercased()) ?? false)
        }
    }
}
