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
    
    @State private var isAddingMember = false
    @State private var editingMember: FamilyMember? = nil
    @State private var currentTip: HealthTip = HealthTip.all.randomElement()!
    
    var body: some View {
        NavigationStack {
            VStack {
                // MARK: - Title
                HStack {
                    Text("Family Member")
                        .font(.title)
                        .bold()
                        .padding(.top, 24)
                    Spacer()
                }
                .padding(.horizontal)
                
                if familyVM.members.isEmpty {
                    Text("You don't have any family members yet. Add one by tapping the '+' button below.")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .padding(.top, 20)
                }
                    
                
                // MARK: - Scrollable Member List
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach($familyVM.members) { $member in
                            MemberRow(member: $member) {
                                editingMember = member
                            }
                        }
                    }
                    .padding()
                }
                
                Spacer()
                
                // MARK: - Randomised Health Tip
                TipCard(currentTip: $currentTip)
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                    .onAppear {
                        currentTip = HealthTip.all.randomElement()!
                    }
                
                // MARK: - Add Member Button
                Button {
                    isAddingMember = true
                } label: {
                    HStack {
                        Image(systemName: "plus")
                            .foregroundColor(.white)
                        Text("Add new member")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
            }
            .task {
                if let accountId = authVM.userId {
                    await familyVM.loadMembers(for: accountId)
                    familyVM.resetHydrationIfNeeded()
                }
            }
            // MARK: - Navigation Destinations
            .navigationDestination(isPresented: $isAddingMember) {
                EditMember(isEditMode: false)
                    .environmentObject(familyVM)
                    .environmentObject(authVM)
            }
            .navigationDestination(item: $editingMember) { member in
                EditMember(isEditMode: true, existingMember: member)
                    .environmentObject(familyVM)
                    .environmentObject(authVM)
            }
        }
    }
}

// MARK: - Subviews

/// Displays a single member row with name, avatar, and edit button.
struct MemberRow: View {
    @Binding var member: FamilyMember
    var onEdit: () -> Void
    
    var body: some View {
        HStack {
            NavigationLink(destination:
                MainTabView(member: $member)
                    .environmentObject(FamilyViewModel())
                    .environmentObject(FoodViewModel())
                    .environmentObject(AuthViewModel())
            ) {
                HStack {
                    // MARK: - Member Image
                    if let base64 = member.imageBase64,
                       let data = Data(base64Encoded: base64),
                       let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.blue, lineWidth: 1.5))
                    } else {
                        // Default placeholder
                        Circle()
                            .fill(Color.purple.opacity(0.2))
                            .frame(width: 50, height: 50)
                            .overlay(
                                Text(String(member.firstName.prefix(1)))
                                    .font(.headline)
                                    .foregroundColor(.purple)
                            )

                    }

                    // MARK: - Name
                    Text("\(member.firstName) \(member.lastName)")
                        .font(.headline)
                        .foregroundColor(.black)
                        .lineLimit(1)
                        .padding(.leading, 4)

                    Spacer()
                }
            }
            .buttonStyle(PlainButtonStyle())

            Button(action: onEdit) {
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


/// Displays a health tip card at the bottom of the page.
struct TipCard: View {
    @Binding var currentTip: HealthTip
    
    var body: some View {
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
    }
}

// MARK: - Health Tip Model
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

// MARK: - Preview
#Preview {
    FamilyPage()
        .environmentObject(FamilyViewModel())
        .environmentObject(FoodViewModel())
        .environmentObject(AuthViewModel())
}
