//
//  FamilyMember.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 26/8/2025.
//
import Foundation
import FirebaseFirestore

/// <#Description#>
struct FamilyMember: Identifiable, Codable {
    @DocumentID var id: String? // Firestore handles document ID
    
    var accountId: String
    var firstName: String
    var lastName: String
    var height: Int
    var weight: Int
    var gender: Gender
    var birthDate: Date
}


enum Gender: String, CaseIterable, Codable {
    case Male
    case Female
}

extension FamilyMember {
    
    var age: Int {
        Calendar.current.dateComponents([.year], from: birthDate, to: Date()).year ?? 0
    }
    
    // Example target formula (Mifflin-St Jeor BMR)
    var calorieTarget: Int {
        let bmr: Double
        if gender == .Male {
            bmr = 10 * Double(weight) + 6.25 * Double(height) - 5 * Double(age) + 5
        } else {
            bmr = 10 * Double(weight) + 6.25 * Double(height) - 5 * Double(age) - 161
        }
        return Int(bmr * 1.2) // sedentary multiplier
    }
    
    var proteinTarget: Int {
        return weight * 2 // example: 2g per kg body weight
    }
    
    var carbsTarget: Int {
        return Int(Double(calorieTarget) * 0.5 / 4) // 50% calories from carbs
    }
    
    var fatTarget: Int {
        return Int(Double(calorieTarget) * 0.25 / 9) // 25% calories from fat
    }
    
    var fibreTarget: Int {
        return 30 // could be fixed or based on age
    }
}

extension FamilyMember {
    func dailyCalories(from meals: [Meal]) -> Int {
        meals.reduce(0) { $0 + $1.totalCalories }
    }
    
    func dailyProtein(from meals: [Meal]) -> Int {
        meals.reduce(0) { $0 + $1.totalProtein }
    }
    
    func dailyCarbs(from meals: [Meal]) -> Int {
        meals.reduce(0) { $0 + $1.totalCarbs }
    }
    
    func dailyFat(from meals: [Meal]) -> Int {
        meals.reduce(0) { $0 + $1.totalFat }
    }
    
    func dailyFibre(from meals: [Meal]) -> Int {
        meals.reduce(0) { $0 + $1.totalFibre }
    }
}

