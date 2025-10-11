//
//  FamilyPage.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 27/8/2025.
//


import SwiftUI

/// Landing page after login / signing up, Displaying lists of family members.
/// - Displays a scrollable list of family members.
/// - Each member row links to their details in `MainTabView`.
/// - Provides an "Edit" button for updating member information.
/// - Shows a health tip at the bottom of the page.
/// - Includes a button to add a new family member.
/// - Depends on: `FamilyViewModel`, `MainTabView`, `EditMember`
struct FamilyPage: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    @EnvironmentObject var foodVM: FoodViewModel
    @EnvironmentObject var authVM: AuthViewModel
    
    @State private var currentTip: HealthTip = HealthTip.all.randomElement()!
    
    var body: some View {
        NavigationStack {
            VStack {
                // Title
                HStack {
                    Text("Family Member")
                        .font(.title)
                        .bold()
                        .padding(.top, 24)
                    Spacer()
                }
                .padding(.horizontal)

                // Scrollable Member List
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach($familyVM.members) { $member in
                            HStack {
                                // Entire row is tappable
                                // TODO Implement Member Details page
                                NavigationLink(destination: MainTabView(member: $member)
                                    .environmentObject(familyVM)
                                    .environmentObject(foodVM)
                                    .environmentObject(authVM)) {
                                    HStack {
                                        Circle()
                                            .fill(Color.purple.opacity(0.2))
                                            .frame(width: 50, height: 50)
                                            .overlay(
                                                Text(String(member.firstName.prefix(1)))
                                                    .font(.headline)
                                                    .foregroundColor(.purple)
                                            )

                                        Text("\(member.firstName) \(member.lastName)")
                                            .font(.headline)
                                            .foregroundColor(.black)

                                        Spacer()
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())

                                NavigationLink(destination: EditMember(isEditMode: true, existingMember: member)
                                    .environmentObject(familyVM)
                                    ){
                                    Image(systemName: "pencil")
                                        .foregroundColor(.gray)
                                        .padding(10)
                                }
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal)
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.25), radius: 3, x: 0, y: 1)
                        }

                    }
                    .padding()
                }

                Spacer()

                // MARK: - Randomised Health Tip
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: currentTip.icon)
                        .font(.system(size: 24))
                        .foregroundColor(.blue)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(currentTip.title)
                            .font(.headline)
                        Text(currentTip.subtitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
                .padding(.horizontal)
                .padding(.bottom, 20)
                .onAppear {
                    // Refresh the tip each time the view appears
                    currentTip = HealthTip.all.randomElement()!
                }


                NavigationLink(destination: EditMember(isEditMode: false)) {
                    HStack {
                        Image(systemName: "plus")
                            .foregroundColor(.white)
                            
                        Text("Add new member")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .font(.system(size: 18, weight: .semibold))
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding(5)
                }
                .padding(.vertical, 10)
                .padding(.horizontal)
                
            }
            .task {
                if let accountId = authVM.userId {
                    await familyVM.loadMembers(for: accountId)
                    familyVM.resetHydrationIfNeeded()
                }
            }
        }
    }
}

struct HealthTip {
    let icon: String
    let title: String
    let subtitle: String

    static let all: [HealthTip] = [
        HealthTip(icon: "sun.max.fill", title: "Don’t Skip Breakfast", subtitle: "Start your day with something light like fruit or yogurt."),
        HealthTip(icon: "figure.walk", title: "Take Small Walks", subtitle: "Even a 10-minute walk can improve circulation and mood."),
        HealthTip(icon: "drop.fill", title: "Stay Hydrated", subtitle: "Drink at least 8 glasses of water throughout the day."),
        HealthTip(icon: "bed.double.fill", title: "Get Enough Sleep", subtitle: "Aim for 7–8 hours of rest for better focus and recovery.")
    ]
}

// Preview
#Preview {
    FamilyPage()
        .environmentObject(FamilyViewModel())
        .environmentObject(FoodViewModel())
        .environmentObject(AuthViewModel())
}

