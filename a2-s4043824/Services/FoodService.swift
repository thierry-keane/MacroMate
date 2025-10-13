//
//  FoodService.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 4/10/2025.
//

import Foundation

/// A simple service class that connects to the **Open Food Facts** API
/// to fetch food product data based on a search query.
///
/// Used by ``FoodViewModel`` to load food items from the web.
class FoodService {
    // base api
    private let baseURL = "https://world.openfoodfacts.org/cgi/search.pl"
    
    /// Fetches food data from the Open Food Facts API.
      ///
      /// - Parameters:
      ///   - query: The keyword to search for (e.g. `"apple"`).
      ///   - pageSize: The number of results to return (default is 50).
      /// - Returns: A list of `Product` objects that match the search term.
      /// - Throws: An error if the URL is invalid or the network request fails.
    func fetchFoods(query: String, pageSize: Int = 50) async throws -> [Product] {
        //  Build the URL with query parameters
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

        //Make sure the final URL is valid
        guard let url = components.url else {
            throw URLError(.badURL)
        }

        //call the api and decode
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(ProductResponse.self, from: data)
        return decoded.products
    }
}
