//
//  FoodItem.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 29/8/2025.
//

import Foundation
import SwiftData

/// A local SwiftData model representing a food item in the app.
///
/// Each `FoodItem` stores macronutrient data (kcal, protein, fat, fibre, carbs)
/// and an optional image URL. It is used by the meal planner and food search features.@Model
/// ### Properties
/// - ``id`` : unique id for each object
/// - ``kcal``: Food calories
/// - ``protein``: Food protein
/// - ``carbs``
/// - ``imageURL``
@Model
final class FoodItem{
    @Attribute(.unique) var id: UUID
    var foodName: String
    var kcal: Int
    // Macros
    var protein: Int = 0
    var fat: Int = 0
    var fibre: Int = 0
    var carbs: Int = 0
    var imageURL: String?
    
    /// ``FoodItem`` constructors
    init(foodName: String, kcal: Int, protein: Int, fat: Int, fibre: Int, carbs: Int, imageURL: String?) {
        self.id = UUID()
        self.foodName = foodName
        self.kcal = kcal
        self.protein = protein
        self.fat = fat
        self.fibre = fibre
        self.carbs = carbs
        self.imageURL = imageURL
    }
}

extension FoodItem {
    /// helper to convert API results into a local ``FoodItem``.
    convenience init(from product: Product) {
        self.init(
            foodName: product.product_name ?? "Unknown",
            kcal: Int(product.nutriments.energyKcal100g ?? 0),
            protein: Int(product.nutriments.proteins100g ?? 0),
            fat: Int(product.nutriments.fat100g ?? 0),
            fibre: Int(product.nutriments.fiber100g ?? 0),
            carbs: Int(product.nutriments.carbohydrates100g ?? 0),
            imageURL: product.image_url
        )
    }
}
