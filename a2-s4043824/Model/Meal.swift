//
//  Meal.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 30/8/2025.
//

import Foundation

/// Meal object to store meal item
struct Meal: Identifiable, Codable{
    var id = UUID()
    var memberId: String?
    var name: String?
    var mealType: MealType
    var foods: [FoodItem]
    var date: Date?
    
    var totalCalories: Int {
        foods.reduce(0) { $0 + $1.kcal }
    }
    var totalProtein: Int {
           foods.reduce(0) { $0 + $1.protein }
       }
       
    var totalCarbs: Int {
       foods.reduce(0) { $0 + $1.carbs }
    }

    var totalFat: Int {
       foods.reduce(0) { $0 + $1.fat }
    }

    var totalFibre: Int {
       foods.reduce(0) { $0 + $1.fibre }
    }
}


enum MealType: String, CaseIterable, Codable, Identifiable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"

    var id: String { self.rawValue }
}
