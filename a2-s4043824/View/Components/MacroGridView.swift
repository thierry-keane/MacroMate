//
//  MacroGridView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 14/10/2025.
//

import SwiftUI

/// Displays a 2x2 grid of MacroCards, reusable across daily and weekly views.
/// calls ``MacroCard``
struct MacroGridView: View {
    var member: FamilyMember
    var meals: [Meal] = []
    var macros: (protein: Int, carbs: Int, fat: Int, fibre: Int)? = nil
    var isWeekly = false
    
    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 16) {
                MacroCard(
                    name: "Protein",
                    current: isWeekly ? macros?.protein ?? 0 : member.dailyProtein(from: meals),
                    target: isWeekly ? member.proteinTarget * 7 : member.proteinTarget,
                    c: .red,
                    iconName: "fish.fill"
                )
                MacroCard(
                    name: "Carbs",
                    current: isWeekly ? macros?.carbs ?? 0 : member.dailyCarbs(from: meals),
                    target: isWeekly ? member.carbsTarget * 7 : member.carbsTarget,
                    c: .yellow,
                    iconName: "fork.knife.circle.fill"
                )
            }
            
            HStack(spacing: 16) {
                MacroCard(
                    name: "Fat",
                    current: isWeekly ? macros?.fat ?? 0 : member.dailyFat(from: meals),
                    target: isWeekly ? member.fatTarget * 7 : member.fatTarget,
                    c: .orange,
                    iconName: "drop.fill"
                )
                MacroCard(
                    name: "Fibre",
                    current: isWeekly ? macros?.fibre ?? 0 : member.dailyFibre(from: meals),
                    target: isWeekly ? member.fibreTarget * 7 : member.fibreTarget,
                    c: .green,
                    iconName: "carrot.fill"
                )
            }
        }
        .padding()
    }
}
