//
//  FoodViewModel.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 4/10/2025.
//

// FoodViewModel.swift
import SwiftUI
import SwiftData

@MainActor
class FoodViewModel: ObservableObject {
    @Published var foods: [FoodItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var hasPreloaded = false
    
    private let service = FoodService()
    var context: ModelContext?
    
    init(context: ModelContext? = nil) {
        self.context = context
    }
    
    func preloadFoods() async {
        guard !hasPreloaded, let context else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            let products = try await service.fetchFoods(query: "apple", pageSize: 50)
            let existing = try context.fetch(FetchDescriptor<FoodItem>())
            var seen = Set(existing.map {
                "\($0.foodName.lowercased().trimmingCharacters(in: .whitespacesAndNewlines))|\($0.kcal)"
            })
            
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
            print("✅ Preloaded \(foods.count) foods from API → DB")
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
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
            print("💾 Saved \(incoming.count) results (duplicates skipped)")
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
