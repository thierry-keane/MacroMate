//
//  a2_s4043824App.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 26/8/2025.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import SwiftData

/// Function provided from firebase
class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()

    return true
  }
}


/// Main App
/// - familyVM ``FamilyViewModel`` is passed to handle logic
/// - authVM ``AuthViewModel`` is passed to handle authentication
/// - foodVM ``FoodViewModel`` is passed to handle food query
@main
struct a2_s4043824App: App {
    @StateObject var familyVM = FamilyViewModel()
    @StateObject var authVM = AuthViewModel()
    @StateObject var foodVM = FoodViewModel()
    
    // register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    
    var body: some Scene {
        WindowGroup {
            LandingView()
                .environmentObject(familyVM)
                .environmentObject(authVM)
                .environmentObject(foodVM)
        }
        .modelContainer(for: [RecipeEntity.self, FoodItem.self])
    }
}
