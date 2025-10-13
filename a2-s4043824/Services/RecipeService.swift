//
//  RecipeService.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 27/9/2025.
//

import Foundation
import SwiftData

/// A service class that handles loading and saving recipe data.
///
/// - Fetches recipes from **TheMealDB** public API.
/// - Saves recipes locally using **SwiftData** for offline access.
///
/// Used by ``RecipeViewModel``
class RecipeService {
    static let shared = RecipeService() // easy access static
    
    /// Fetches a batch of recipes from TheMealDB API.
       ///
       /// - Parameter limit: The maximum number of recipes to load (default 100).
       /// - Returns: An array of ``Recipe`` objects.
       /// - Throws: An error if the API call or decoding fails.
    func fetchBatchRecipes(limit: Int = 100) async throws -> [Recipe] {
        var allRecipes: [Recipe] = []
        
        // loop from a to z
        for letter in "abcdefghijklmnopqrstuvwxyz" { //randomise recipe search
            guard let url = URL(string: "https://www.themealdb.com/api/json/v1/1/search.php?f=\(letter)") else { continue }
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(RecipeResponse.self, from: data)
            
            if let meals = decoded.meals {
                allRecipes.append(contentsOf: meals)
            }
            
            // stop if limit
            if allRecipes.count >= limit {
                return Array(allRecipes.prefix(limit))
            }
        }
        return allRecipes
    }
    
    /// Saves a list of recipes into the local SwiftData database.
    ///
    /// - Parameters:
    ///   - recipes: The recipes to save.
    ///   - context: The SwiftData ``ModelContext`` used for persistence.
    func saveRecipesToSwiftData(_ recipes: [Recipe], context: ModelContext) {
        do {
            try context.delete(model: RecipeEntity.self) // clear old
            for recipe in recipes {
                let entity = RecipeEntity(from: recipe)
                context.insert(entity)
            }
            try context.save()
        } catch {
            print("Failed to save recipes: \(error)")
        }
    }
}

