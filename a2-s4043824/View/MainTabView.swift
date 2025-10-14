//
//  MainTabView.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 29/8/2025.
//
import SwiftUI


/// Handles tab view for each ``FamilyMember``
/// ### Contains 4 tabs:
///- ``Members_Home``
///- ``Members_Planner``
///- ``Members_Food``
///- ``Profile``
struct MainTabView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var familyVM: FamilyViewModel
    @EnvironmentObject var foodVM: FoodViewModel
    @Binding var member: FamilyMember
    
    @State var selectedTab = 0
    var body: some View {
        TabView(selection: $selectedTab){
            Members_Home(member: $member)
                .tabItem{
                    Image(systemName: "house")
                    Text("Home")
                }
                .tag(0)
            
            Members_Planner(member: $member)
                .environmentObject(familyVM)
                .environmentObject(foodVM)
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Planner")
                }
                .tag(1)
            
            Members_Food(member: $member)
                .environmentObject(familyVM)
                .environmentObject(foodVM)
                .tabItem {
                    Image(systemName: "bookmark")
                    Text("Food")
                }
                .tag(2)
            
            Profile()
                .tabItem {
                    Image(systemName: "person")
                    Text("Profile")
                }
                .tag(3)
        }
        .padding(.bottom, 6)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle()) // keeps tap area full
                }
                .frame(width: 44, height: 44)
            }
            ToolbarItem(placement: .principal) {
                Text(member.firstName)
                    .font(.title)
                    .bold()
            }
        }
    }
    
    private func titleForTab(_ tab: Int) -> String {
           switch tab {
           case 0: return "Home"
           case 1: return "Planner"
           case 2: return "Food"
           case 3: return "Profile"
           default: return ""
           }
       }
}

#Preview {
    MainTabView(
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
    
