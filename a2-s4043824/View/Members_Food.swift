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
    @EnvironmentObject var familyVM: FamilyViewModel
    @Environment(\.modelContext) private var context
    @StateObject private var recipeVM = RecipeViewModel()
    
    @Query private var recipes: [RecipeEntity]
    
    @State private var selectedTab = "Food"
    let food_tabs = ["Food", "Recipe", "Meal"]
    @State private var searchText:String = ""
    
    // Dummy Food Data
    let allFoods: [FoodItem] = [
        FoodItem(foodName: "Eggs", kcal: 70, protein: 6, fat: 5, fibre: 0, carbs: 1),
        FoodItem(foodName: "Banana", kcal: 105, protein: 1, fat: 0, fibre: 3, carbs: 27),
        FoodItem(foodName: "Oats", kcal: 389, protein: 17, fat: 7, fibre: 10, carbs: 66),
        FoodItem(foodName: "Chicken Breast", kcal: 165, protein: 31, fat: 4, fibre: 0, carbs: 0),
        FoodItem(foodName: "White Rice", kcal: 206, protein: 4, fat: 0, fibre: 1, carbs: 45),
        FoodItem(foodName: "Broccoli", kcal: 55, protein: 5, fat: 1, fibre: 5, carbs: 11),
        FoodItem(foodName: "Salmon", kcal: 208, protein: 20, fat: 13, fibre: 0, carbs: 0),
        FoodItem(foodName: "Almonds", kcal: 579, protein: 21, fat: 50, fibre: 12, carbs: 22),
        FoodItem(foodName: "Sweet Potato", kcal: 86, protein: 2, fat: 0, fibre: 3, carbs: 20),
        FoodItem(foodName: "Greek Yogurt", kcal: 59, protein: 10, fat: 0, fibre: 0, carbs: 3),
        FoodItem(foodName: "Avocado", kcal: 160, protein: 2, fat: 15, fibre: 7, carbs: 9)
    ]
    
    @Binding var member: FamilyMember
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            searchBar
            tabSelector
            
            ScrollView {
                contentSection
                    .padding()
            }
            
            Spacer()
            addMealButton
        }
    }
}

// MARK: - Content Sections
extension Members_Food {
    @ViewBuilder
    private var contentSection: some View {
        switch selectedTab {
        case "Food":
            foodSection
        case "Recipe":
            recipeSection
        case "Meal":
            mealSection
        default:
            EmptyView()
        }
    }
    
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
    
    private var tabSelector: some View {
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
    
    // MARK: - Sections
    private var foodSection: some View {
        ForEach(allFoods.filter {
            searchText.isEmpty ? true : $0.foodName.lowercased().contains(searchText.lowercased())
        }) { food in
            FoodRow(food: food, deleteAction: {})
        }
    }
    
    @ViewBuilder
    private var recipeSection: some View {
        let columns = [GridItem(.flexible()), GridItem(.flexible())]
        
        VStack {
            if recipeVM.isLoading {
                ProgressView("Loading recipes...")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else if let error = recipeVM.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .padding()
            } else {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(recipes.filter { recipe in
                        searchText.isEmpty ||
                        (recipe.strMeal?.lowercased().contains(searchText.lowercased()) ?? false) ||
                        (recipe.strArea?.lowercased().contains(searchText.lowercased()) ?? false) ||
                        (recipe.strCategory?.lowercased().contains(searchText.lowercased()) ?? false)
                    }) { recipe in
                        NavigationLink(destination: RecipeDetailsView(recipe: recipe)) {
                            RecipeCard(recipe: recipe)
                                .frame(height: 320)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding()
            }
        }
        .task {
            if recipes.isEmpty {
                await recipeVM.loadRecipes(context: context)
            }
        }
    }
    
    private var mealSection: some View {
        VStack(spacing: 16) {
            ForEach(member.savedMeals.filter {
                searchText.isEmpty ? true :
                ($0.name?.lowercased().contains(searchText.lowercased()) ?? false)
            }) { meal in
                HStack {
                    NavigationLink(destination: MealDetailsView(meal: meal, member: $member)) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(meal.name ?? meal.mealType.rawValue)
                                .font(.headline)
                            
                            Text(meal.foods.map { $0.foodName }.joined(separator: " + "))
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Spacer()
                    
                    Button(action: {
                        familyVM.deleteMeal(for: member, mealId: meal.id)
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.gray)
                            .padding(10)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
            }
        }
    }
    
    @ViewBuilder
    private var addMealButton: some View {
        if selectedTab == "Meal" {
            NavigationLink(destination: Text("Add Meal(to be implemented)")) {
                HStack {
                    Image(systemName: "plus")
                        .foregroundColor(.white)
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
}

// MARK: - Row View
struct FoodRow: View {
    var food: FoodItem
    var deleteAction: () -> Void
    
    var body: some View {
        NavigationLink(destination: Food_Details(food: food)) {
            HStack {
                Circle()
                    .fill(Color.purple.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Text(String(food.foodName.prefix(1)))
                            .font(.headline)
                            .foregroundColor(.purple)
                    )
                
                VStack(alignment: .leading, spacing: 5) {
                    Text(food.foodName)
                        .font(.headline)
                        .foregroundColor(.black)
                    Text("\(Int(food.kcal)) calories")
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
