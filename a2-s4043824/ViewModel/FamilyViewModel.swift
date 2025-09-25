//
//  FamilyViewModel.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 27/8/2025.
//
import SwiftUI

/// Handles most of the app logic &
/// Stores FamilyMember array "members"
class FamilyViewModel: ObservableObject { // adding members logic
    @Published var members: [FamilyMember] = [ // dummy Data
        .init(firstName: "Arthur",
              lastName: "Shelby",
              height: 164,
              weight: 68,
              gender: .Male,
              birthDate: Calendar.current.date(from: DateComponents(year: 2005, month: 11, day: 5))!,
              dailyCalories: 1200,
              protein: 60,
              carbs: 80,
              fat: 30,
              fibre: 30,
              water: 3,
              calorieTarget: 1800,
              proteinTarget: 80,
              carbsTarget: 90,
              fatTarget: 60,
              fibreTarget: 40
              ),
        .init(firstName: "Ada",
              lastName: "Shelby",
              height: 162,
              weight: 50,
              gender: .Female,
              birthDate: Calendar.current.date(from: DateComponents(year: 2007, month: 10, day: 14))!,
              dailyCalories: 800,
              protein: 23,
              carbs: 15,
              fat: 30,
              fibre: 40,
              water: 7,
              calorieTarget: 1500,
              proteinTarget: 80,
              carbsTarget: 70,
              fatTarget: 50,
              fibreTarget: 40
              ),
        .init(firstName: "John",
              lastName: "Shelby",
              height: 172,
              weight: 62,
              gender: .Male,
              birthDate: Calendar.current.date(from: DateComponents(year: 2001, month: 5, day: 40))!,
              dailyCalories: 1600,
              protein: 60,
              carbs: 90,
              fat: 30,
              fibre: 30,
              water: 3,
              calorieTarget: 1800,
              proteinTarget: 80,
              carbsTarget: 90,
              fatTarget: 60,
              fibreTarget: 40
              ),
        .init(firstName: "Elizabeth",
              lastName: "Shelby",
              height: 158,
              weight: 48,
              gender: .Female,
              birthDate: Calendar.current.date(from: DateComponents(year: 1990, month: 1, day: 28))!,
              dailyCalories: 900,
              protein: 60,
              carbs: 80,
              fat: 30,
              fibre: 30,
              water: 6,
              calorieTarget: 1400,
              proteinTarget: 80,
              carbsTarget: 90,
              fatTarget: 60,
              fibreTarget: 40
              )
    ]
    
    /// Add new ``FamilyMember`` into members array
    /// - Parameters:
    ///   - firstName: New Member First name
    ///   - lastName: New Member Last name
    ///   - height: New Member Height
    ///   - weight: New Member Weight
    ///   - gender: New Member Gender
    ///   - birthDate:New Member birth date
    func addMember(firstName: String, lastName: String, height: Int, weight: Int, gender: Gender, birthDate: Date){
        let newMember = FamilyMember(
            firstName: firstName,
            lastName: lastName,
            height: height,
            weight: weight,
            gender: gender,
            birthDate: birthDate
        )
            
        members.append(newMember)
    }
    
    /// Handles Member details update.
    /// - Parameters:
    ///   - member: takes in FamilyMember obj to check which member to updates.
    ///   - firstName:
    ///   - lastName:
    ///   - height:
    ///   - weight:
    ///   - gender:
    ///   - birthDate:
    func updateMember(_ member: FamilyMember, firstName: String, lastName: String, height: Int, weight: Int, gender: Gender, birthDate: Date) {
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index].firstName = firstName
            members[index].lastName = lastName
            members[index].height = height
            members[index].weight = weight
            members[index].gender = gender
            members[index].birthDate = birthDate
        }
    }
    
    /// Handles member deletion
    /// - Parameter member:
    func deleteMember(_ member: FamilyMember) {
        members.removeAll { $0.id == member.id }
    }
    
    
    /// Handles adding water log to specific member
    /// - Parameter member:
    func incrementWater(for member: FamilyMember) {
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            if members[index].water < 10 {
                members[index].water += 1
            }
        }
    }
    
    
    //TODO: Define what this function do
    /// <#Description#>
    /// - Parameters:
    ///   - member: <#member description#>
    ///   - foodId: <#foodId description#>
    func deleteFood(for member: FamilyMember?, foodId: UUID) {
        guard let member = member else { return }
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index].testFood.removeAll { $0.id == foodId }
        }
    }
    
    
    /// Delete meal from specific member
    /// - Parameters:
    ///   - member: which member
    ///   - mealId: which meals
    func deleteMeal(for member: FamilyMember, mealId: UUID) {
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index].savedMeals.removeAll { $0.id == mealId }
            }
        }
    }

extension FamilyViewModel {
    func incrementCalories(for member: FamilyMember, by amount: Int) {
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index].dailyCalories = min(members[index].dailyCalories + amount,
                                               members[index].calorieTarget)
        }
    }

    func incrementProtein(for member: FamilyMember, by grams: Int) {
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index].protein = min(members[index].protein + grams,
                                         members[index].proteinTarget)
        }
    }

    func incrementCarbs(for member: FamilyMember, by grams: Int) {
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index].carbs = min(members[index].carbs + grams,
                                       members[index].carbsTarget)
        }
    }

    func incrementFat(for member: FamilyMember, by grams: Int) {
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index].fat = min(members[index].fat + grams,
                                     members[index].fatTarget)
        }
    }

    func incrementFibre(for member: FamilyMember, by grams: Int) {
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index].fibre = min(members[index].fibre + grams,
                                       members[index].fibreTarget)
        }
    }
}
