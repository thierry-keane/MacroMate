//
//  Members_Home.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 28/8/2025.
//

import SwiftUI

///  Custom view to display progressive circular chart
struct CircularProgressView: View { // cirlce chart
    var progress: Double
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 12)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.blue, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int(progress * 100))%")
                .font(.title2)
                .bold()
        }
        .frame(width: 110, height: 110)
    }
}

/// Custom view to display weekly calorie bar chart
struct WeeklyBarChart: View { // weekly chart with dummy data
    var weeklyData: [Int]
    var maxValue: Double
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            ForEach(Array(weeklyData.enumerated()), id: \.offset) { index, value in
                VStack {
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: 20, height: CGFloat(Double(value) / maxValue) * 150)
                    Text("\(Int(value))")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Text(shortDay(for: index))
                        .font(.caption)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 200)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(20)
    }
    
    private func shortDay(for index: Int) -> String {
        let days = ["S", "M", "T", "W", "T", "F", "S"]
        return days[index]
    }
}

struct MacroCard: View { // each card view
    var name: String
    var current: Int
    var target: Int
    var c: Color
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(name)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
            
            Text("\(current) / \(target)g")
                .font(.system(size: 18, weight: .medium))
                .frame(maxWidth: .infinity, alignment: .center)
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
        .frame(minHeight: 120)
        .background(c)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
    }
}

/// Each ``FamilyMember``'s home page, displaying overall summary of calorie intake.
///  ### Overview
///  - Daily circle chart of calorie ``CircularProgressView``
///  - Daily intake of macros
///  - Weekly bar graphs of calorie intake ``WeeklyBarChart``
///  - weekly intake of macros
struct Members_Home: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var familyVM: FamilyViewModel
    
    @State private var selectedTab = "Daily"
    let tabs = ["Daily", "Weekly"]
    //TODO: implement weekly page
    
    @Binding var member: FamilyMember
    
    var body: some View {
        VStack{
            Spacer()
            //Daily Weekly selection
            HStack{
                ForEach(tabs, id: \.self){tab in
                    Button(action: {
                        selectedTab = tab
                    }){
                        Text(tab)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .frame(maxHeight: 35)
                            .foregroundColor(selectedTab == tab ? .white : .black)
                            .background(selectedTab == tab ? Color.blue : Color.clear)
                            .cornerRadius(20)
                    }
                }
            }
            .padding(6)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(25)
            .padding(.horizontal)
            .frame(maxWidth: .infinity)
            .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
            
            
            ScrollView{
                let todaysMeals = familyVM.getMeals(for: member.id ?? "")
                let weeklyMeals = familyVM.getMeals(for: member.id ?? "")
                let weeklyCalories = [1000, 1200, 1500, 2000, 1800, 2200, 1900] // TODO: compute properly

                if selectedTab == "Daily"{
                    //Calorie Chart
                    HStack(spacing: 20){
                        CircularProgressView(
                            progress: Double(member.dailyCalories(from:todaysMeals)) / Double(member.calorieTarget)
                        )
                        
                        VStack(alignment: .leading, spacing: 6){
                            Text("\(member.dailyCalories(from:todaysMeals)) / \(member.calorieTarget)")
                                .font(.title2)
                            Text("Calories")
                            
                            NavigationLink(destination: Text("Detailed Macros Break Down (to be implemented)")
                                .navigationTitle("Macros Breakdown")){
                                    Text("Go Deeper")
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .frame(height: 150)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)
                    .padding(.horizontal)
                    .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
                    
                    // Water tracker
                    HStack(spacing: 20) {
                        VStack(spacing: 8){
                            let water = familyVM.waterIntake[member.id ?? ""] ?? 0
                            HStack(spacing: 10){
                                
                                ForEach(0..<5) { i in
                                    Image(systemName: "drop.fill")
                                        .foregroundColor(i < water ? .blue : .gray.opacity(0.3)) // example: 6/8
                                }
                            }
                            
                            HStack(spacing: 10){
                                ForEach(5..<10) { i in
                                    Image(systemName: "drop.fill")
                                        .foregroundColor(i < water ? .blue : .gray.opacity(0.3)) // example: 6/8
                                }
                            }
                        }
                        
                        Button(action: {
                            familyVM.incrementWater(for: member)
                        }) {
                            Image(systemName: "plus")
                                .foregroundColor(.white)
                                .padding(1)
                            Text("I drank a glass of water")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.vertical)
                        }
                        .padding(.horizontal)
                        .background(.blue)
                        .cornerRadius(10)
                        
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)
                    .padding(.top)
                    .padding(.horizontal)
                    .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
                    
                } else{
                    VStack(alignment: .leading) {
                        WeeklyBarChart(
                            weeklyData: weeklyCalories,
                            maxValue: Double(member.calorieTarget)
                       )
                       
                       NavigationLink(destination: Text("Weekly Breakdown (to be implemented)")
                           .navigationTitle("Weekly Breakdown")) {
                           Text("Go Deeper")
                               .font(.caption)
                               .foregroundColor(.blue)
                               .frame(maxWidth: .infinity, alignment: .trailing)
                       }
                   }
                   .padding()
                   .frame(maxWidth: .infinity)
                   .background(Color(.systemGray6))
                   .cornerRadius(20)
                   .padding(.horizontal)
                   .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
                }
                //macros bar
                
                VStack(spacing: 20) {
                    HStack(spacing: 16) {
                        MacroCard(name: "Protein", current: member.dailyProtein(from: todaysMeals), target: member.proteinTarget, c: Color.red)
                        MacroCard(name: "Carbs", current: member.dailyCarbs(from: todaysMeals), target: member.carbsTarget, c: Color.yellow)
                    }
                    HStack(spacing: 16) {
                        MacroCard(name: "Fat", current: member.dailyFat(from: todaysMeals), target: member.fatTarget, c: Color.orange)
                        MacroCard(name: "Fibre", current: member.dailyFibre(from: todaysMeals), target: member.fibreTarget, c: Color.green)
                    }
                }
                .padding()
                
            }
        }
    }
}

#Preview {
    Members_Home(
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
}
