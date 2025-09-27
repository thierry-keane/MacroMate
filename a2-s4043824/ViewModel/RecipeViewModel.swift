//
//  RecipeViewModel.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 27/9/2025.
//

import Foundation
import SwiftData

@MainActor
class RecipeViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func loadRecipes(context: ModelContext) async {
        isLoading = true
        do {
            let apiRecipes = try await RecipeService.shared.fetchBatchRecipes(limit: 100)
                
            RecipeService.shared.saveRecipesToSwiftData(apiRecipes, context: context)
           
        } catch {
            errorMessage = "Failed to load recipes: \(error.localizedDescription)"
        }
        isLoading = false
    }
}
