//
//  RecipeResponse.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 27/9/2025.
//

/// This struct wraps the JSON response to help parse API 
struct RecipeResponse: Codable{
    let meals: [Recipe]?
}
