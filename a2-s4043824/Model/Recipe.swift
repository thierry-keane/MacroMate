//
//  Recipe.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 30/8/2025.
//

import Foundation

/// Recipe object to store recipes
struct Recipe: Identifiable {
    var id = UUID()
    var name: String
    var cuisine: String
    var category: String
    var ingredients: [String]
    var steps: [String]
    var imageName: String
}
