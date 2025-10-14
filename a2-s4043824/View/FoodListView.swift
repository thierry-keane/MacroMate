//
//  FoodListView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 28/9/2025.
//

import SwiftUI
import SwiftData

/// Displays a searchable list of available foods.
/// - Pulls data from both the local SwiftData store and the OpenFoodFacts API.
/// - Can operate in two modes:
///   1. **Normal navigation mode:** opens food details on tap.
///   2. **Selection mode:** returns selected food to parent view (e.g., planner).
struct FoodListView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject var viewModel: FoodViewModel

    /// Query saved foods from SwiftData
    @Query(sort: \FoodItem.foodName) private var savedFoods: [FoodItem]

    var searchText: String
    /// Optional selection handler — if set, disables navigation
    var onSelect: ((FoodItem) -> Void)? = nil

    var body: some View {
        VStack {
            if viewModel.isLoading {
                VStack {
                    Spacer()
                    ProgressView("Loading foods...")
                        .padding(.top, 20)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.errorMessage {
                Text("Error: \(error)")
                    .foregroundColor(.red)
            } else { // all food list
                let displayedFoods = viewModel.foods.isEmpty ? savedFoods : viewModel.foods

                if displayedFoods.isEmpty { // if empty show no food with preload button
                    VStack(spacing: 16) {
                        Spacer()
                        VStack(spacing: 10) {
                            Text("No foods found.")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            
                            Button("Preload 50 Foods") {
                                Task { await viewModel.preloadFoods() }
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(viewModel.hasPreloaded)
                            .opacity(viewModel.hasPreloaded ? 0.5 : 1)
                        }
                        Spacer()
                    }
                } else { // show food
                    ForEach(displayedFoods.filter {
                        searchText.isEmpty ? true :
                        $0.foodName.localizedCaseInsensitiveContains(searchText)
                    }) { food in
                        if let onSelect {
                            // Selection mode for AddFoodToPlannerView
                            Button(action: { onSelect(food) }) {
                                FoodRow(food: food)
                            }
                            .buttonStyle(.plain)
                        } else {
                            // Default navigation mode for Food page
                            NavigationLink(destination: Food_Details(food: food)) {
                                FoodRow(food: food)
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            viewModel.context = context

            // Preload on first open if database empty
            if savedFoods.isEmpty {
                Task {
                    await viewModel.preloadFoods()
                }
            }
        }
    }
}

