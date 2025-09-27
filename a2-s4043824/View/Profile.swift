//
//  Profile.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 29/8/2025.
//

import SwiftUI

/// Account's profile page
/// ### Overview
/// - Account emails
/// - Edit profile
/// - Notification
/// - Logout button
struct Profile : View {
    
    @State private var showLogoutConfirm = false
    
    @EnvironmentObject var authVM: AuthViewModel
    
    var body: some View {
        VStack(alignment: .center ,spacing: 30){
            
            // profile header
            HStack(alignment: .center ,spacing: 20) {
                Circle()
                    .fill(Color.purple.opacity(0.2))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Text(String(authVM.email.prefix(1)))
                            .font(.headline)
                            .foregroundColor(.purple)
                    )
                VStack(alignment: .leading, spacing: 4){
                    
                    Text(authVM.email)
                        .font(.headline)
                    
                }
                Spacer()
            }
            .padding(.top, 40)
            .padding(.horizontal, 30)
            
            // profile menu
            VStack(alignment: .leading){
                NavigationLink(destination: Text("Edit Profile Page (to be implemented)")
                    .navigationTitle("Edit Profile")){
                    Text("Edit Profile")
                        .font(.system(size: 23))
                        .foregroundColor(.black)
                }
                .padding(4)
                
                Divider()
                
                NavigationLink(destination: Text("Notification Setting page (to be implemented)")
                    .navigationTitle("Notification")){
                    Text("Notification")
                        .font(.system(size: 23))
                        .foregroundColor(.black)
                }
                .padding(4)
                
                Divider()
                
                Button{
                    showLogoutConfirm = true
                }label: {Text("Log Out")
                        .font(.system(size: 23))
                        .foregroundColor(.black)
                }
                .padding(4)
                
                .alert("Are you sure you want to log out?", isPresented: $showLogoutConfirm){
                    Button("Cancel", role: .cancel){}
                    Button("Log Out"){
                        Task{
                            await authVM.signOut()
                        }
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
            .padding(.horizontal)
            
            Spacer()
        }
    }
}


#Preview {
    Profile()
        .environmentObject(AuthViewModel())
}
