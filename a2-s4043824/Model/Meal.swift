//
//  Meal.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 30/8/2025.
//

import Foundation


/// A record of food eaten by a `FamilyMember`.
///
/// Each ``Meal`` belongs to a member (via ``memberId`` if you add it).
/// A meal contains multiple ``FoodItem``s and provides computed
/// totals for calories, protein, carbs, fat, and fibre.
///
/// ### Properties
/// - ``id``: Unique ID for the meal (currently local UUID).
/// - ``name``: Optional custom name (e.g. "Post-Workout").
/// - ``mealType``: Breakfast, Lunch, or Dinner.
/// - ``foods``: Array of ``FoodItem``s eaten in this meal.
/// - ``date``: The date/time when the meal was logged.
/// - ``totalCalories`` / ``totalProtein`` / etc.: Auto-calculated sums from ``foods``.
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
