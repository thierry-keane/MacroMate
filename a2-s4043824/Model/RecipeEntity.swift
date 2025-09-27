//
//  RecipeEntity.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 28/9/2025.
//
import SwiftData
import Foundation

@Model
class RecipeEntity{
    @Attribute(.unique) var idMeal: String
    var strMeal: String?
    var strArea: String?
    var strCategory: String?
    var strInstructions: String?
    var strMealThumb: String?
    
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
