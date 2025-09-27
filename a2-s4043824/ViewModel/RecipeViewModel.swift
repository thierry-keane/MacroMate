//
//  RecipeViewModel.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 27/9/2025.
//

import Foundation

@MainActor
class RecipeViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    
    func loadRecipes() async {
        isLoading = true
        do {
            let result = try await RecipeService.shared.fetchBatchRecipes(limit: 100)
            recipes = result
        } catch {
            errorMessage = "Failed to load recipes: \(error.localizedDescription)"
        }
        isLoading = false
    }
}
