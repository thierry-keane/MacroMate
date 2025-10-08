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

                // Health tip TODO: RANDOMIZE each time
                HStack {
                    Image(systemName: "checkmark")
                        .font(.system(size: 24))
                        .foregroundColor(.black)
                    VStack(alignment: .leading, spacing: 4){
                        Text("Don't Skip Breakfast")
                            .font(.headline)
                        Text("even a simple smoothie, toast with peanut butter, or yogurt with fruit helps start the day right.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.leading, 29)
                    
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.5), radius: 2, x: 0, y: 1)
                .padding(.horizontal)
                .padding(.bottom, 20)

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
                }
            }
        }
    }
}

// Preview
#Preview {
    FamilyPage()
        .environmentObject(FamilyViewModel())
        .environmentObject(FoodViewModel())
        .environmentObject(AuthViewModel())
}

