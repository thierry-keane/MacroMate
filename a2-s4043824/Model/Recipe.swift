//
//  Recipe.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 30/8/2025.
//

import Foundation

/// Recipe object to store recipes, the field here match what the API returned.
struct Recipe: Identifiable, Codable {
    let idMeal: String?
    let strMeal: String?
    let strArea: String?
    let strCategory: String?
    let strInstructions: String?
    let strMealThumb: String?
    
    var id: String{ idMeal ?? UUID().uuidString }
}
