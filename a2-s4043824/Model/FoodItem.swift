//
//  FoodItem.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 29/8/2025.
//

import Foundation

/// Food item object for each food
struct FoodItem: Identifiable, Codable{
    var id = UUID()
    var foodName: String
    var kcal: Int
    // Macros
    var protein: Int = 0
    var fat: Int = 0
    var fibre: Int = 0
    var carbs: Int = 0
    var imageName: String?
}
