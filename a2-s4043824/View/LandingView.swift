//
//  LandingView.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 30/8/2025.
//

import SwiftUI

/// Landing page after user open the app, shows app logo for 2.5 seconds
struct LandingView: View {
    @State private var isActive = false
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var familyVM: FamilyViewModel
    @EnvironmentObject var foodVM: FoodViewModel
    
    var body: some View {
        if isActive {
            if authVM.isAuthenticated {
                FamilyPage()
                    .environmentObject(familyVM)
                    .environmentObject(foodVM)
            } else{
                LoginView().environmentObject(authVM)
            }
        } else {
            VStack {
                Spacer()
                
                (
                    Text("Macro")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(.black)
                    + Text("Mate")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(.blue)
                )
                .padding(.bottom, 10)
                
                Text("made easy calorie-tracking app")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGray6))
            .onAppear {
                // Show splash for 2.5s
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation {
                        isActive = true
                    }
                }
            }
        }
    }
}

#Preview {
    LandingView().environmentObject(AuthViewModel())
        .environmentObject(FamilyViewModel())
}
