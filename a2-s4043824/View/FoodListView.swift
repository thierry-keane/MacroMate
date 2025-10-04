//
//  FoodListView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 28/9/2025.
//

import SwiftUI
import SwiftData

struct FoodListView: View {
    @Environment(\.modelContext) private var context

    // @Query syntax — no need for explicit FetchDescriptor
    @Query(sort: \FoodItem.foodName) private var savedFoods: [FoodItem]

    // ViewModel (context will be assigned onAppear)
    @EnvironmentObject var viewModel: FoodViewModel

    var searchText: String

    var body: some View {
        VStack {
            if viewModel.isLoading {
                VStack{
                    Spacer()
                    ProgressView("Loading foods...")
                        .padding(.top, 20)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.errorMessage {
                Text("Error: \(error)")
                    .foregroundColor(.red)
            } else {
                // Filter search results
                let displayedFoods = viewModel.foods.isEmpty ? savedFoods : viewModel.foods

                if displayedFoods.isEmpty {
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
                } else {
                    ForEach(displayedFoods.filter {
                        searchText.isEmpty ? true :
                        $0.foodName.localizedCaseInsensitiveContains(searchText)
                    }) { food in
                        FoodRow(food: food)
                    }
                }
            }
        }
        .onAppear {
            // Give the view model the real SwiftData context from environment
            viewModel.context = context

            // Preload on first open if database empty
            if savedFoods.isEmpty {
                Task{
                    await viewModel.preloadFoods()
                }
            }
        }
    }
}

// MARK: - FoodRow (unchanged)
private struct FoodRow: View {
    var food: FoodItem

    var body: some View {
        NavigationLink(destination: Food_Details(food: food)) {
            HStack {
                if let urlString = food.imageURL, let url = URL(string: urlString) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            Color.gray.opacity(0.2)
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure:
                            Image(systemName: "photo")
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(.gray)
                                .padding(8)
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.purple.opacity(0.2))
                        .frame(width: 50, height: 50)
                        .overlay(
                            Text(String(food.foodName.prefix(1)))
                                .font(.headline)
                                .foregroundColor(.purple)
                        )
                }


                VStack(alignment: .leading, spacing: 5) {
                    Text(food.foodName)
                        .font(.headline)
                        .foregroundColor(.black)
                    Text("\(food.kcal) calories")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                Spacer()
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
    }
}
