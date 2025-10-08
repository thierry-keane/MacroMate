//
//  Members_Food.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 29/8/2025.
//

import SwiftUI
import SwiftData

/// Displaying list of ``FoodItem``, ``Recipe``, user saved ``Meal``.
/// ### Overview
/// - Search bar to search foods, meals, & recipe
/// - Navigation bar to switch between foods, meals and recipe
/// - add food and add meal button
struct Members_Food: View {
    @State private var selectedTab = "Food"
    @State private var searchText = ""
    @State private var searchTask: Task<Void, Never>? = nil
    @EnvironmentObject var familyVM: FamilyViewModel
    @Binding var member: FamilyMember
    
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var foodVM: FoodViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Search bar stays here
            searchBar
            
            // Tab selector stays here
            tabSelector
            
            ScrollView {
                VStack(spacing: 13){
                    switch selectedTab {
                    case "Food":
                        FoodListView(searchText: searchText)
                            .environmentObject(foodVM)
                    case "Recipe":
                        RecipeListView(searchText: searchText)
                    case "Meal":
                        MealListView(member: $member, meals: familyVM.getMeals(for: member.id ?? ""), searchText: searchText)
                    default:
                        EmptyView()
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
            }
            
            Spacer()
            
            if selectedTab == "Meal" {
                addMealButton
            }
        }
        .onAppear {
            foodVM.context = context
            // Preload if there’s nothing saved yet
            if foodVM.foods.isEmpty {
                Task{
                    await foodVM.preloadFoods()
                }
            }
        }
        .padding(.top, -25)
    }
}

// MARK: - Subcomponents that stay in Members_Food
extension Members_Food {
    
    @ViewBuilder
    private var searchBar: some View {
        VStack(spacing: 8) {
            // Search field
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)

                TextField("Search \(selectedTab)...", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .onChange(of: searchText) { newValue in
                        guard selectedTab == "Food" else { return }

                        // Cancel any ongoing search task
                        searchTask?.cancel()

                        // Debounce typing (0.5s delay)
                        searchTask = Task {
                            try? await Task.sleep(nanoseconds: 500_000_000)
                            guard !Task.isCancelled else { return }

                            await foodVM.searchFoods(query: newValue)
                        }
                    }
            }
            .padding(10)
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding(.horizontal)

            // Save search results button
            if selectedTab == "Food",
               !searchText.isEmpty,
               !foodVM.foods.isEmpty {
                Button {
                    Task {
                        await foodVM.searchAndSave(query: searchText)
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "tray.and.arrow.down.fill")
                        Text("Save search results")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .padding(.horizontal)
                .transition(.opacity)
            }
        }
    }
    
    @ViewBuilder
    private var tabSelector: some View {
        let food_tabs = ["Food", "Recipe", "Meal"]
        
        HStack {
            ForEach(food_tabs, id: \.self) { tab in
                Button(action: { selectedTab = tab }) {
                    Text(tab)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .frame(maxHeight: 35)
                        .foregroundColor(selectedTab == tab ? .white : .black)
                        .background(selectedTab == tab ? Color.blue : Color.clear)
                        .cornerRadius(20)
                }
            }
        }
        .padding(6)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(25)
        .padding(.horizontal)
        .frame(maxWidth: .infinity)
        .padding(.top, 15)
    }
    
    private var addMealButton: some View {
        NavigationLink(destination: Text("Add Meal(to be implemented)")) {
            HStack {
                Image(systemName: "plus").foregroundColor(.white)
                Text("Add new Meal")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .font(.system(size: 18, weight: .semibold))
            .padding()
            .background(Color.blue)
            .cornerRadius(12)
            .padding(5)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .padding(.bottom, 5)
    }
}


#Preview {
    Members_Food(
        member: .constant(FamilyMember(
            accountId: "123",
            firstName: "John",
            lastName: "Doe",
            height: 180,
            weight: 75,
            gender: .Male,
            birthDate: Date(),
        ))
    )
    .environmentObject(FamilyViewModel())
    .modelContainer(for: [RecipeEntity.self, FoodItem.self])
}
