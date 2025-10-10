//
//  FoodSelectionView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 9/10/2025.
//

import SwiftUI
import SwiftData

struct FoodSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var viewModel: FoodViewModel

    @Query(sort: \FoodItem.foodName) private var savedFoods: [FoodItem]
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
