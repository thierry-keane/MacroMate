//
//  AddMealView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 9/10/2025.
//

import SwiftUI
import SwiftData
import FirebaseFirestore

/// A screen for creating a custom meal made up of multiple foods.
/// - Allows selecting foods, adjusting their portion, and saving the meal.
/// - Interacts with `FamilyViewModel` to store meals in Firebase.
struct AddMealView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var foodVM: FoodViewModel
    @EnvironmentObject private var familyVM: FamilyViewModel

    @Binding var member: FamilyMember
    
    @State private var mealName = ""
    @State private var selectedFoods: [FoodItem] = []
    @State private var foodPortions: [UUID: Double] = [:]
    @State private var showFoodPicker = false
    @State private var errorMessage: String?

    // Computed totals
    private var totalKcal: Int {
        selectedFoods.reduce(0) { total, food in
            total + Int(Double(food.kcal) * (foodPortions[food.id] ?? 100) / 100.0)
        }
    }

    private var totalProtein: Int {
        selectedFoods.reduce(0) { total, food in
            total + Int(Double(food.protein) * (foodPortions[food.id] ?? 100) / 100.0)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.black)
                }
                Text("Create New Meal")
                    .font(.title2)
                    .bold()
                Spacer()
            }
            .padding(.horizontal)

            // Meal name field
            TextField("Meal name (e.g., Chicken Rice Bowl)", text: $mealName)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)

            // Selected foods list
            if selectedFoods.isEmpty { // if no foods
                VStack(spacing: 12) {
                    Text("No foods added yet.")
                        .foregroundColor(.gray)
                    Button("Add Foods") {
                        showFoodPicker.toggle()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else { //show foods
                ScrollView {
                    ForEach(selectedFoods) { food in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(food.foodName)
                                    .font(.headline)
                                Spacer()
                                Text("\(Int(Double(food.kcal) * (foodPortions[food.id] ?? 100) / 100.0)) kcal")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }

                            HStack {
                                Text("Portion: \(Int(foodPortions[food.id] ?? 100))g")
                                Slider(value: Binding(
                                    get: { foodPortions[food.id] ?? 100 },
                                    set: { foodPortions[food.id] = $0 }
                                ), in: 10...500, step: 10)
                            }

                            Divider()
                        }
                        .padding(.horizontal)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Total: \(totalKcal) kcal, \(totalProtein)g protein")
                            .font(.headline)
                    }
                    .padding()
                }

                // Add food button
                Button(action: { showFoodPicker.toggle() }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add More Foods")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .padding(.horizontal)
            }

            Spacer()

            // Save button
            Button {
                Task { let success = await familyVM.saveMeal(
                    for: member,
                    mealName: mealName,
                    selectedFoods: selectedFoods,
                    portions: foodPortions
                )
                if success { dismiss() } }
            } label: {
                HStack {
                    Image(systemName: "tray.and.arrow.down.fill")
                        .foregroundColor(.white)
                    Text("Save Meal")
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
            .disabled(mealName.isEmpty || selectedFoods.isEmpty)

            if let error = errorMessage {
                Text(error).foregroundColor(.red).padding(.horizontal)
            }
        }
        .sheet(isPresented: $showFoodPicker) {
            FoodSelectionView(onSelect: { food in
                if !selectedFoods.contains(where: { $0.id == food.id }) {
                    selectedFoods.append(food)
                    foodPortions[food.id] = 100
                }
            })
            .environmentObject(foodVM)
        }
    }
}
