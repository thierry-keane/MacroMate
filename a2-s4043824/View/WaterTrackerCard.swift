//
//  WaterTrackerCard.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 29/9/2025.
//

import SwiftUI

/// Displays water intake tracker
struct WaterTrackerCard: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    var member: FamilyMember
    
    var body: some View {
        let water = familyVM.waterIntake[member.id ?? ""] ?? 0
        
        HStack(spacing: 20) {
            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    ForEach(0..<5) { i in
                        Image(systemName: "drop.fill")
                            .foregroundColor(i < water ? .blue : .gray.opacity(0.3))
                    }
                }
                HStack(spacing: 10) {
                    ForEach(5..<10) { i in
                        Image(systemName: "drop.fill")
                            .foregroundColor(i < water ? .blue : .gray.opacity(0.3))
                    }
                }
            }
            
            Button(action: { familyVM.incrementWater(for: member) }) {
                HStack {
                    Image(systemName: "plus")
                        .foregroundColor(.white)
                    Text("I drank a glass of water")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.vertical)
                }
            }
            .padding(.horizontal)
            .background(Color.blue)
            .cornerRadius(10)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .cornerRadius(20)
        .padding(.horizontal)
        .shadow(color: .black.opacity(0.2), radius: 3, x: 0, y: 1)
    }
}
