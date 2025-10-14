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
/// ### Tabs
/// - **Food** : Search or preload items from API / database.
/// - **Recipe** : Browse preloaded recipe cards.
/// - **Meal** : View or add custom user meals.
struct Members_Food: View {
    @State private var selectedTab = "Food"
    @State private var searchText = ""
    
    // search bar
    @State private var searchTask: Task<Void, Never>? = nil
    @EnvironmentObject var familyVM: FamilyViewModel
    @Binding var member: FamilyMember
    
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var foodVM: FoodViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Search bar
            SearchBar(placeholder: "Search \(selectedTab)...", text: $searchText) { query in
                if selectedTab == "Food" {
                    await foodVM.searchFoods(query: query)
                }
            }
            
            if selectedTab == "Food",
                  !searchText.isEmpty,
                  !foodVM.foods.isEmpty {
                   Button {
                       Task { await foodVM.searchAndSave(query: searchText) }
                   } label: {
                       HStack(spacing: 8) {
                           Image(systemName: "tray.and.arrow.down.fill")
                           Text("Save search results").fontWeight(.semibold)
                       }
                       .frame(maxWidth: .infinity)
                   }
                   .buttonStyle(.borderedProminent)
                   .tint(.blue)
                   .padding(.horizontal)
                   .transition(.opacity)
               }

            // Reusable tab selector
            TabSelector(tabs: ["Food", "Recipe", "Meal"], selectedTab: $selectedTab)
            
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

///extension contains add meal button
extension Members_Food {
    ///buttton to add another new meal calls ``AddMealView``
    private var addMealButton: some View {
        NavigationLink(destination:
            AddMealView(member: $member)
                .environmentObject(familyVM)
                .environmentObject(foodVM)
               
        ) {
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
    .environmentObject(FoodViewModel())
    .modelContainer(for: [RecipeEntity.self, FoodItem.self])
}
