//
//  RecipeService.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 27/9/2025.
//

import Foundation
import SwiftData

class RecipeService {
    static let shared = RecipeService()
    
    func fetchBatchRecipes(limit: Int = 100) async throws -> [Recipe] {
        var allRecipes: [Recipe] = []
        
        for letter in "abcdefghijklmnopqrstuvwxyz" { //randomise recipe search
            guard let url = URL(string: "https://www.themealdb.com/api/json/v1/1/search.php?f=\(letter)") else { continue }
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(RecipeResponse.self, from: data)
            
            if let meals = decoded.meals {
                allRecipes.append(contentsOf: meals)
            }
            
            if allRecipes.count >= limit {
                return Array(allRecipes.prefix(limit))
            }
        }
        return allRecipes
    }
    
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

