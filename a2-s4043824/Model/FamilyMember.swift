//
//  FamilyMember.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 26/8/2025.
//
import Foundation

/// FamilyMember object
///
struct FamilyMember: Identifiable{
    var id = UUID()
    var image: String?
    var firstName: String
    var lastName: String
    var height: Int
    var weight: Int
    var gender: Gender
    var birthDate: Date
    
    var age: Int { // count age dynamiclly
        Calendar.current.dateComponents([.year], from: birthDate, to: Date()).year ?? 0
    }
    
    var testFood: [FoodItem] = [ // dummy data
        .init(foodName: "Banana", kcal: 105, protein: 1, fat: 0, fibre: 3, carbs: 27),
        .init(foodName: "Apple", kcal: 95, protein: 1, fat: 0, fibre: 3, carbs: 20),
        .init(foodName: "Orange", kcal: 62)
    ]
    
    //Daily Totals set to 0 as default
    var dailyCalories: Int = 0
    var protein: Int = 0
    var carbs: Int = 0
    var fat: Int = 0
    var fibre: Int = 0
    var water: Int = 0   // glasses logged today
    
    //targets, now use dummy data will be computed later on
    var calorieTarget: Int = 2400
    var proteinTarget: Int = 120
    var carbsTarget: Int = 120
    var fatTarget: Int = 100
    var fibreTarget: Int = 70

    //meals
    var breakfast: [FoodItem] = []
    var lunch: [FoodItem] = []
    var dinner: [FoodItem] = []
    
    var weeklyCalories: [Int] = [1800, 2000, 1700, 2100, 1950, 2400, 2000] // Example dummy data
    
    //TODO: implement data handling from actual data
    // dummy meals
    var meals: [Meal] = [
        Meal(mealType: .breakfast, foods: [
            FoodItem(foodName: "Oats", kcal: 250, protein: 8, fat: 4, fibre: 5, carbs: 45)
        ]),
        Meal(mealType: .lunch, foods: [
            FoodItem(foodName: "Chicken Salad", kcal: 400, protein: 35, fat: 15, fibre: 6, carbs: 20)
        ]),
        Meal(mealType: .dinner, foods: [
            FoodItem(foodName: "Grilled Salmon", kcal: 500, protein: 40, fat: 25, fibre: 3, carbs: 10)
        ])
    ]
    
    //dummy saved meals
    var savedMeals: [Meal] = [
        Meal(
            name: "Power Breakfast",
            mealType: .breakfast,
            foods: [
                FoodItem(foodName: "Oats", kcal: 389, protein: 17, fat: 7, fibre: 10, carbs: 66),
                FoodItem(foodName: "Banana", kcal: 105, protein: 1, fat: 0, fibre: 3, carbs: 27)
            ],
            date: Date()
        ),
        Meal(
            name: "Chicken & Rice",
            mealType: .lunch,
            foods: [
                FoodItem(foodName: "Chicken Breast", kcal: 165, protein: 31, fat: 4, fibre: 0, carbs: 0),
                FoodItem(foodName: "White Rice", kcal: 206, protein: 4, fat: 0, fibre: 1, carbs: 45),
                FoodItem(foodName: "Broccoli", kcal: 55, protein: 5, fat: 1, fibre: 5, carbs: 11)
            ],
            date: Date()
        ),
        Meal(
            name: "Light Dinner",
            mealType: .dinner,
            foods: [
                FoodItem(foodName: "Eggs", kcal: 70, protein: 6, fat: 5, fibre: 0, carbs: 1),
                FoodItem(foodName: "Broccoli", kcal: 55, protein: 5, fat: 1, fibre: 5, carbs: 11)
            ],
            date: Date()
        )
    ]

}

enum Gender: String, CaseIterable, Codable {
    case Male
    case Female
}
