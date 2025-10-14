//
//  FoodViewModel.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 4/10/2025.
//

// FoodViewModel.swift
import SwiftUI
import SwiftData

/// ViewModel responsible for managing food data across the app.
///
/// ### Overview
/// - Fetches food information from the **OpenFoodFacts API** via ``FoodService``
/// - Saves and retrieves results from local **SwiftData** storage
/// - Handles preloading, searching, and caching of ``FoodItem``s
///
/// This class follows the **MVVM pattern** and is annotated with `@MainActor`
/// to ensure all published properties safely update the UI.
@MainActor
class FoodViewModel: ObservableObject {
    //published state
    @Published var foods: [FoodItem] = [] // list of foods
    @Published var isLoading = false // loading indicator
    @Published var errorMessage: String? //error message
    @Published var hasPreloaded = false
    
    private let service = FoodService() // api service handler
    var context: ModelContext?   //swiftdata context
    
    init(context: ModelContext? = nil) {
        self.context = context
    }
    
    /// Loads a default batch of 50 foods (e.g. “apple”) into SwiftData on first launch.
    ///
    /// Prevents duplicates by checking both food name and calorie value before saving.
    func preloadFoods() async {
        guard !hasPreloaded, let context else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            // fetch sample product from api
            let products = try await service.fetchFoods(query: "apple", pageSize: 50)
            let existing = try context.fetch(FetchDescriptor<FoodItem>())
            
            // unique set to avoid duplicates
            var seen = Set(existing.map {
                "\($0.foodName.lowercased().trimmingCharacters(in: .whitespacesAndNewlines))|\($0.kcal)"
            })
            
            // insert new food
            for p in products {
                let f = FoodItem(from: p)
                let key = "\(f.foodName.lowercased().trimmingCharacters(in: .whitespacesAndNewlines))|\(f.kcal)"
                if seen.insert(key).inserted {
                    context.insert(f)
                }
            }
            
            try context.save()
            foods = try context.fetch(FetchDescriptor<FoodItem>())
            hasPreloaded = true
            print("Preloaded \(foods.count) foods from API → DB")
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    /// Searches for foods from the API by a query term.
    /// Updates the `foods` list and handles task cancellation safely when users type quickly.
    /// ### Parameter:
    /// - query  (String): search query
    func searchFoods(query: String) async {
        guard !query.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let products = try await service.fetchFoods(query: query)
            // Only update if the task wasn't cancelled midway
            guard !Task.isCancelled else { return }
            await MainActor.run {
                self.foods = products.map { FoodItem(from: $0) }
            }
        } catch is CancellationError {
            //Do nothing — cancellation is expected when user types fast
        } catch {
            await MainActor.run {
                self.errorMessage = "Error: \(error.localizedDescription)"
            }
        }
    }

    /// Searches foods from the API **and saves them locally** to SwiftData.
    /// Avoids duplicates using a name–kcal identifier and stores results for offline reuse.
    ///   /// ### Parameter:
    /// - query  (String): search query
    func searchAndSave(query: String) async {
        guard !query.isEmpty, let context else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            let products = try await service.fetchFoods(query: query)
            let incoming = products.map { FoodItem(from: $0) }
            foods = incoming
            
            let existing = try context.fetch(FetchDescriptor<FoodItem>())
            var seen = Set(existing.map {
                "\($0.foodName.lowercased().trimmingCharacters(in: .whitespacesAndNewlines))|\($0.kcal)"
            })
            
            for f in incoming {
                let key = "\(f.foodName.lowercased().trimmingCharacters(in: .whitespacesAndNewlines))|\(f.kcal)"
                if seen.insert(key).inserted {
                    context.insert(f)
                }
            }
            
            try context.save()
            print("Saved \(incoming.count) results (duplicates skipped)")
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
