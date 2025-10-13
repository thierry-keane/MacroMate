//
//  FoodRow.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 9/10/2025.
//

import SwiftUI

/// A row that represent single ``FoodItem`` displaying it's Image, name and it's calories and protein
struct FoodRow: View {
    ///the food item
    var food: FoodItem
    /// shows or not delete button
    var showDelete: Bool = false
    /// action when delete
    var onDelete: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            // Food image or placeholder
            if let urlString = food.imageURL, let url = URL(string: urlString) {
                // load image async
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        Color.gray.opacity(0.2)
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure:
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.gray)
                            .padding(8)
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.purple.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Text(String(food.foodName.prefix(1)))
                            .font(.headline)
                            .foregroundColor(.purple)
                    )
            }

            // Food details
            VStack(alignment: .leading, spacing: 5) {
                Text(food.foodName)
                    .font(.headline)
                    .foregroundColor(.black)
                Text("\(food.kcal) kcal • \(food.protein)g protein")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }

            Spacer()

            // Optional delete button
            if showDelete, let onDelete {
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                        .padding(.trailing, 6)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}
