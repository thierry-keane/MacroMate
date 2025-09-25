//
//  a2_s4043824App.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 26/8/2025.
//

import SwiftUI

/// Main App
/// familyVM ``FamilyViewModel`` is passed to handle logic
@main
struct a1_s4043824App: App {
    @StateObject var familyVM = FamilyViewModel()
    
    var body: some Scene {
        WindowGroup {
            LandingView()
                .environmentObject(familyVM)
        }
    }
}
