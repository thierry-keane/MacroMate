//
//  RecipeEntity.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 28/9/2025.
//
import SwiftData
import Foundation

/// A local SwiftData model that represents a saved recipe.
///
/// Used to store recipes fetched from **TheMealDB API** so that
/// users can access them offline without reloading from the internet.
@Model
class RecipeEntity{
    /// unique meal id
    @Attribute(.unique) var idMeal: String
    /// Meal name
    var strMeal: String?
    /// Meal region
    var strArea: String?
    var strCategory: String?
    var strInstructions: String?
    /// Recipe image url
    var strMealThumb: String?
    
    /// Main constructor for ``RecipeEntity``
    init(idMeal: String, strMeal: String?, strArea: String?, strCategory: String?, strInstructions: String?, strMealThumb: String?) {
        self.idMeal = idMeal
        self.strMeal = strMeal
        self.strArea = strArea
        self.strCategory = strCategory
        self.strInstructions = strInstructions
        self.strMealThumb = strMealThumb
    }
    
}

extension RecipeEntity {
    convenience init(from recipe: Recipe) {
        self.init(
            idMeal: recipe.idMeal ?? UUID().uuidString,
            strMeal: recipe.strMeal,
            strArea: recipe.strArea,
            strCategory: recipe.strCategory,
            strInstructions: recipe.strInstructions,
            strMealThumb: recipe.strMealThumb
        )
    }
}
