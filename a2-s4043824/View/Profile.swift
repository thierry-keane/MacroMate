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
    
    let dummyName: String = "Thomas Shelby"
    let dummyEmail: String = "tom.shelby@GarissonLtd.com"
    
    var body: some View {
        VStack(alignment: .center ,spacing: 30){
            
            // profile header
            HStack(alignment: .center ,spacing: 20) {
                Circle()
                    .fill(Color.purple.opacity(0.2))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Text(String(dummyName.prefix(1)))
                            .font(.headline)
                            .foregroundColor(.purple)
                    )
                VStack(alignment: .leading, spacing: 4){
                    Text(dummyName)
                        .font(.title)
                        .foregroundColor(.black)
                    Text(dummyEmail)
                        .font(.subheadline)
                    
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
                
                NavigationLink(destination: Text("Logout confirmation Page (to be implemented)")
                    .navigationTitle("Log out")){
                    Text("Log Out")
                        .font(.system(size: 23))
                        .foregroundColor(.black)
                }
                .padding(4)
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
}
