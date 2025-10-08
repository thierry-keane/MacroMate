//
//  AddFoodToPlannerView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 8/10/2025.
//
import SwiftUI
import SwiftData

struct AddFoodToPlannerView: View{
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var familyVM: FamilyViewModel
    @EnvironmentObject private var foodVM: FoodViewModel
    
    @Binding var member: FamilyMember
    var mealType: MealType
    var date: Date
    
    @Query(sort: \FoodItem.foodName) private var foods: [FoodItem]
    @State private var selectedFood: FoodItem? = nil
    @State private var portion: Double = 100.0
    
    @State private var selectedTab = "Food"
    @State private var searchText = ""
    @State private var searchTask: Task<Void, Never>? = nil
    
    var body: some View{
        VStack(alignment: .leading, spacing: 16){
            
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
            
            searchBar
            
            tabSelector
            
            ScrollView {
                VStack(spacing: 13){
                    switch selectedTab {
                    case "Food":
                        FoodListView(searchText: searchText){ food in
                            selectedFood = food
                        }
                            .environmentObject(foodVM)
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

extension AddFoodToPlannerView{
    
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
        let food_tabs = ["Food", "Meal"]
        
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
