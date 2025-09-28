//
//  FamilyViewModel.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 27/8/2025.
//
import SwiftUI
import FirebaseFirestore

/// Handles most of the app logic &
/// Stores FamilyMember array "members"
@MainActor
class FamilyViewModel: ObservableObject { // adding members logic
    @Published var members: [FamilyMember] = []
    @Published var allMeals: [Meal] = []
    @Published var waterIntake: [String: Int] = [:]
    @Published var errorMessage:String? = nil
    @Published var isLoading:Bool = false
    
    private let db = Firestore.firestore()
    
    // TODO: Later, load meals from Firestore into allMeals
    
    func loadMembers(for accountId: String) async{
        self.isLoading = true
        self.errorMessage = nil
        
        do{
            let snapShot = try await db.collection("familyMembers")
            .whereField("accountId", isEqualTo: accountId)
            .getDocuments()
            
            let loaded = try snapShot.documents.compactMap{
                try $0.data(as: FamilyMember.self)
            }

            self.members = loaded
            self.isLoading = false
            
        } catch{
            self.errorMessage = "Failed to load members: \(error.localizedDescription)"
            self.isLoading = false
        }
    }
    
    
    /// Add new ``FamilyMember`` to ``members``
    /// - Parameter member: the member obj to be added
    func addMember(_ member: FamilyMember) async {
        self.errorMessage = nil
        
        do {
            let docRef = try await db.collection("familyMembers").addDocument(from: member)
            var savedMember = member
            savedMember.id = docRef.documentID

            self.members.append(savedMember)
            
        } catch {
            self.errorMessage = "Failed to update member: \(error.localizedDescription)"
        }
    }
    
    
    /// Handles Member details update.
    /// - Parameters:
    ///   - member: takes in FamilyMember obj to check which member to updates.
    // Update an existing member
    func updateMember(_ member: FamilyMember) async {
        guard let id = member.id else { return }  // Firestore doc ID
        self.errorMessage = nil
        do {
            try await db.collection("familyMembers").document(id).setData(from: member)
            if let index = self.members.firstIndex(where: { $0.id == id }) {
                self.members[index] = member
            }
        } catch {
            self.errorMessage = "Failed to update member: \(error.localizedDescription)"
        }
    }
    
    /// Handles member deletion
    /// - Parameter member:
    func deleteMember(_ member: FamilyMember) async {
        guard let id = member.id else { return }
        self.errorMessage = nil
        do {
            try await db.collection("familyMembers").document(id).delete()
            self.members.removeAll { $0.id == id }
        } catch {
            self.errorMessage = " Failed to delete member: \(error.localizedDescription)"
        }
    }
    
    func deleteMeal(_ meal: Meal) {
        allMeals.removeAll { $0.id == meal.id }
        // TODO: also delete from Firestore
    }
    
    func weeklyCalories(for memberId: String) -> [Int] {
        let calendar = Calendar.current
        var result: [Int] = []

        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                let dayMeals = allMeals.filter {
                    $0.memberId == memberId &&
                    calendar.isDate($0.date ?? Date(), inSameDayAs: date)
                }
                let total = dayMeals.reduce(0) { $0 + $1.totalCalories }
                result.insert(total, at: 0) // keep chronological order
            }
        }
        return result
    }
    
    // Increment water
       func incrementWater(for member: FamilyMember) {
           guard let id = member.id else { return }
           waterIntake[id, default: 0] += 1
           if waterIntake[id]! > 10 {   // cap at 10
               waterIntake[id] = 10
           }
       }

       // Reset water (e.g., at midnight if you want)
       func resetWater(for member: FamilyMember) {
           guard let id = member.id else { return }
           waterIntake[id] = 0
       }
}

extension FamilyViewModel {
    func getMeals(for memberId: String) -> [Meal] {
        // Later: fetch from Firestore
        return allMeals.filter { $0.memberId == memberId }
    }
}
    

