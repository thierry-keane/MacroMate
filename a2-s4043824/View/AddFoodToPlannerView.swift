//
//  AddFoodToPlannerView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 8/10/2025.
//
import SwiftUI
import SwiftData


/// A screen that lets the user add foods or saved meals to their daily planner.
/// - Shows two tabs: **Food** (single item) and **Meal** (pre-saved template)
/// - Uses both ``FoodViewModel`` and ``FamilyViewModel`` for data handling.
struct AddFoodToPlannerView: View{
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var familyVM: FamilyViewModel
    @EnvironmentObject private var foodVM: FoodViewModel
    
    @Binding var member: FamilyMember
    var mealType: MealType
    var date: Date
    
    // query food from swift data
    @Query(sort: \FoodItem.foodName) private var foods: [FoodItem]
    @State private var selectedFood: FoodItem? = nil
    @State private var portion: Double = 100.0
    
    @State private var selectedTab = "Food"
    @State private var searchText = ""
    @State private var searchTask: Task<Void, Never>? = nil
    
    var body: some View{
        VStack(alignment: .leading, spacing: 16){
            
            // header 'x' button and title
            HStack(spacing: 15){
                Button(action: {
                    dismiss()
                }){
                    Image(systemName: "xmark")
                        .foregroundColor(.black)
                }
                       
                Text("Add Food to \(mealType.rawValue)")
                    .font(.title2)
                    .bold()
            }
            .padding()
            .padding(.horizontal)
            
            SearchBar(placeholder: "Search \(selectedTab)...", text: $searchText) { query in
                if selectedTab == "Food" {
                    await foodVM.searchFoods(query: query)
                }
            }

            TabSelector(tabs: ["Food", "Meal"], selectedTab: $selectedTab)
            
            ScrollView {
                VStack(spacing: 13){
                    switch selectedTab {
                    case "Food":
                        FoodListView(searchText: searchText){ food in
                            selectedFood = food
                        }
                            .environmentObject(foodVM)
                    case "Meal":
                        MealListView(
                            member: $member,
                            meals: familyVM.getMeals(for: member.id ?? ""),
                            searchText: searchText
                        ) { selectedMeal in
                            Task{
                                await familyVM.addTemplateMealToPlanner(
                                    for: member,
                                    mealType: mealType,
                                    date: date,
                                    templateMeal: selectedMeal
                                )
                                dismiss()
                            }
                        }
                    default:
                        EmptyView()
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
            }
            
            Spacer()
            
            if let food = selectedFood {
                VStack(alignment: .leading, spacing: 10) {
                    Divider()

                    HStack {
                        Text("Selected: \(food.foodName)")
                            .font(.headline)
                        Spacer()
                        Button {
                            selectedFood = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }

                    HStack {
                        Text("Portion: \(Int(portion)) g")
                        Slider(value: $portion, in: 10...500, step: 10)
                    }

                    Button {
                        Task{
                            if let selectedFood {
                                await familyVM.addFoodToPlanner(
                                    for: member,
                                    mealType: mealType,
                                    date: date,
                                    food: selectedFood,
                                    portion: portion
                                )
                                dismiss()
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add to \(mealType.rawValue.capitalized)")
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                        .font(.system(size: 18, weight: .semibold))
                        .background(Color.blue)
                        .cornerRadius(12)
                        .padding(5)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
                .shadow(radius: 2)
                .transition(.move(edge: .bottom))
            }
        }
    }
}

#Preview {
    AddFoodToPlannerView(
        member: .constant(FamilyMember(
            accountId: "123",
                firstName: "John",
                lastName: "Doe",
                height: 180,
                weight: 75,
                gender: .Male,
                birthDate: Date()
        )), mealType: .breakfast, date: Date())
        .environmentObject(FamilyViewModel())
        .environmentObject(FoodViewModel())
}
