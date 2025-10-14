//
//  RecipeViewModel.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 27/9/2025.
//

import Foundation
import SwiftData

/// ViewModel responsible for managing recipe data in the app.
///
/// ### Overview
/// - Fetches a batch of recipes from the **MealDB API** via ``RecipeService``
/// - Saves results into local **SwiftData** storage for offline access
/// - Tracks loading and error states for smooth UI updates
///
/// Used by views such as ``RecipeListView`` and ``RecipeDetailsView``.
@MainActor
class RecipeViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    /// Fetches a batch of recipes from the API and stores them in SwiftData.
    ///
    /// - Parameter context: The `ModelContext` used for local persistence.
    /// - Important: Runs on the main actor to ensure thread-safe UI updates.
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
