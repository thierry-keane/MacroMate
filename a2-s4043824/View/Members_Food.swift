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
    @Binding var member: FamilyMember
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // 🔎 Search bar stays here
            searchBar
            
            // 🗂 Tab selector stays here
            tabSelector
            
            ScrollView {
                VStack(spacing: 13){
                    switch selectedTab {
                    case "Food":
                        FoodListView(searchText: searchText)
                    case "Recipe":
                        RecipeListView(searchText: searchText)
                    case "Meal":
                        MealListView(member: $member, searchText: searchText)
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
    }
}

// MARK: - Subcomponents that stay in Members_Food
extension Members_Food {
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search \(selectedTab)...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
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
            firstName: "John",
            lastName: "Doe",
            height: 180,
            weight: 75,
            gender: .Male,
            birthDate: Date(),
            dailyCalories: 800,
            protein: 70,
            carbs: 110,
            fat: 40,
            fibre: 15,
            water: 6
        ))
    )
    .environmentObject(FamilyViewModel())
    .modelContainer(for: [RecipeEntity.self])
}
