//
//  FoodService.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 4/10/2025.
//

import Foundation

class FoodService {
    private let baseURL = "https://world.openfoodfacts.org/cgi/search.pl"

    func fetchFoods(query: String, pageSize: Int = 50) async throws -> [Product] {
        guard var components = URLComponents(string: baseURL) else {
            throw URLError(.badURL)
        }

        components.queryItems = [
            URLQueryItem(name: "search_terms", value: query),
            URLQueryItem(name: "search_simple", value: "1"),
            URLQueryItem(name: "action", value: "process"),
            URLQueryItem(name: "json", value: "1"),
            URLQueryItem(name: "page_size", value: "\(pageSize)")
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(ProductResponse.self, from: data)
        return decoded.products
    }
}
