//
//  FoodResponse.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 4/10/2025.
//

import Foundation

/// Response object returned by Open Food Facts API
/// Contains an array of ``Product``
struct ProductResponse: Codable {
    let products: [Product]
}

/// Single product object returned from the API
/// Includes Name,      ``nutriments``(macros), & image url.
struct Product: Codable {
    let product_name: String?
    let nutriments: Nutriments
    let image_url: String?
}

/// a blueprint of Nutriments per 100 g. (kcal, protein, fat, carbs, fibre)
struct Nutriments: Codable {
    let energyKcal100g: Double?
    let proteins100g: Double?
    let fat100g: Double?
    let carbohydrates100g: Double?
    let fiber100g: Double?
    
    enum CodingKeys: String, CodingKey {
        case energyKcal100g = "energy-kcal_100g"
        case proteins100g = "proteins_100g"
        case fat100g = "fat_100g"
        case carbohydrates100g = "carbohydrates_100g"
        case fiber100g = "fiber_100g"
    }
    
    //decoder to handle double or string values from API
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        func decodeDouble(for key: CodingKeys) -> Double? {
           if let val = try? container.decode(Double.self, forKey: key) {
               return val
           } else if let str = try? container.decode(String.self, forKey: key) {
               return Double(str)
           }
           return nil
        }

        // decode all nutrients val
        energyKcal100g = decodeDouble(for: .energyKcal100g)
        proteins100g = decodeDouble(for: .proteins100g)
        fat100g = decodeDouble(for: .fat100g)
        carbohydrates100g = decodeDouble(for: .carbohydrates100g)
        fiber100g = decodeDouble(for: .fiber100g)
    }
}

//safe commit!
