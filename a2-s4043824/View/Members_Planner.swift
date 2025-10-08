//
//  Members_Planner.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 29/8/2025.
//

import SwiftUI

/// Members planner page, main page for each members to log food.
/// ###Overview
/// - Date Selector
/// - Add meal button

struct Members_Planner: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject private var familyVM: FamilyViewModel
    @EnvironmentObject private var foodVM: FoodViewModel
    
    @State private var selectedDateIndex = 0
    private let days: [Date] = {
        let calendar = Calendar.current
        let today = Date()
        return (0..<21).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }()
    @Binding var member: FamilyMember
    @State private var meals: [Meal] = []
    @State private var showAddFoodSheet = false
    @State private var selectedMealType: MealType? = nil


    var body: some View {
        
        VStack(alignment: .leading, spacing: 20){
            
            ScrollView(.horizontal, showsIndicators: false){
                HStack(spacing: 16){
                    ForEach(days.indices, id: \.self){ index in
                        let date = days[index]
                        VStack(spacing: 0){
                            Text(dayNumber(for:date))
                                .font(.headline)
                                .frame(width: 32, height: 32)
                            Text(shortWeekday(for: date))
                                .font(.caption)

                        }
                        .frame(width: 44, height: 40)
                        .padding(5)
                        .background(selectedDateIndex == index ? Color.blue : Color.clear)
                        .foregroundColor(selectedDateIndex == index ? .white : .black)
                        .cornerRadius(10)
                        .onTapGesture {
                            selectedDateIndex = index
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(11)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(25)
            .padding(.horizontal)
            .padding(.top, 15)
            
            ScrollView{
                VStack {
                   ForEach(MealType.allCases, id: \.self) { type in
                       mealSection(for: type)
                   }
               }
               .padding(.horizontal)
            }
            Spacer()
        }
        .padding(.top, -25)
        .sheet(isPresented: $showAddFoodSheet, onDismiss : {
            Task {await loadMealsForSelectedDate()}
        }){
            if let mealType = selectedMealType {
                AddFoodToPlannerView(
                    member: $member,
                    mealType: mealType,
                    date: days[selectedDateIndex]
                )
                .environmentObject(familyVM)
                .environmentObject(foodVM)
            }
        }
        .task {
            await loadMealsForSelectedDate()
        }
        .onChange(of: selectedDateIndex) { _ in
            Task {
                await loadMealsForSelectedDate()
            }
        }
    }
    
    // Each meal view
    func mealSection(for type: MealType) -> some View {
       let meal = meals.first { $0.mealType == type && $0.memberId == member.id } //Find correct meal by type
       
       return VStack(alignment: .leading) {
           HStack {
               Text(type.rawValue)   // Dynamic meal name (Breakfast/Lunch/Dinner)
                   .font(.title2)
                   .bold()
               
               Spacer()
               
               Text("\(meal?.totalCalories ?? 0) kcal")   // Show total kcal per meal
                   .font(.subheadline)
           }
           .padding(.horizontal, 14)
           
           // Show foods if available
           if let foods = meal?.foods, !foods.isEmpty {
               ForEach(foods) { food in
                   HStack {
                       NavigationLink(destination: Text("\(food.foodName) details (to be implemented)")) {
                           HStack {
                               Circle()
                                   .fill(Color.purple.opacity(0.2))
                                   .frame(width: 32, height: 32)
                                   .overlay(
                                       Text(String(food.foodName.prefix(1)))
                                           .font(.caption)
                                           .foregroundColor(.purple)
                                   )
                               
                               VStack(alignment: .leading) {
                                   Text(food.foodName)
                                       .font(.headline)
                                       .foregroundColor(.black)
                                   Text("\(food.kcal) kcal")
                                       .font(.caption)
                                       .foregroundColor(.gray)
                               }
                           }
                       }
                       .buttonStyle(PlainButtonStyle())
                       
                       Spacer()
                    
                       Button(action: {
                           // TODO: delete food logic
                       }) {
                           Image(systemName: "xmark")
                               .foregroundColor(.gray)
                       }
                   }
                   .frame(maxWidth: .infinity)
                   .padding()
                   .background(Color.white)
                   .cornerRadius(12)
                   .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
               }
               .padding(.horizontal, 8)
           }
           
           // Add new food button
           Button {
               selectedMealType = type
               showAddFoodSheet = true
           } label: {
               HStack {
                   Image(systemName: "plus")
                       .foregroundColor(.blue)
                   Text("Add new food")
                       .font(.headline)
                       .foregroundColor(.blue)
               }
               .frame(maxWidth: .infinity)
               .padding()
               .background(Color.white)
               .cornerRadius(12)
               .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
           }
           .padding(.horizontal, 8)

       }
       .padding(.vertical, 8)
    }
    
    @MainActor
    func loadMealsForSelectedDate() async {
        guard let memberId = member.id else { return }
        let selectedDate = days[selectedDateIndex]
        meals = await familyVM.fetchMeals(for: memberId, on: selectedDate)
    }

    func shortWeekday(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E" // Mon, Tue, etc.
        return formatter.string(from: date)
    }
    
    func dayNumber(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d" // Day number
        return formatter.string(from: date)
    }
}

#Preview {
    Members_Planner(
        member: .constant(FamilyMember(
            accountId: "123",
                firstName: "John",
                lastName: "Doe",
                height: 180,
                weight: 75,
                gender: .Male,
                birthDate: Date()
        ))
        )
    .environmentObject(FamilyViewModel())
    .environmentObject(FoodViewModel())
}
