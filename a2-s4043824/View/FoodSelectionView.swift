//
//  FoodSelectionView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 9/10/2025.
//

import SwiftUI
import SwiftData

/// A  view that allows the user to select a food item from the local database.
/// - Used by ``AddMealView`` to pick foods when building a custom meal.
/// - Supports simple text-based filtering and returns the selected food via a closure.
struct FoodSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var viewModel: FoodViewModel
    /// Query all saved foods from SwiftData, sorted alphabetically
    @Query(sort: \FoodItem.foodName) private var savedFoods: [FoodItem]
    /// Callback when a food is chosen
    var onSelect: (FoodItem) -> Void

    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            VStack {
                TextField("Search foods...", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .padding()

                List {
                    ForEach(savedFoods.filter {
                        searchText.isEmpty ? true :
                        $0.foodName.localizedCaseInsensitiveContains(searchText)
                    }) { food in
                        Button(action: {
                            //return selected food
                            onSelect(food)
                            dismiss()
                        }) {
                            HStack {
                                Text(food.foodName)
                                Spacer()
                                Text("\(food.kcal) kcal")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Food")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}
