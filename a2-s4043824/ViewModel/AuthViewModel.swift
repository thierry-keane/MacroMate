//
//  AuthViewModel.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 26/9/2025.
//

import Foundation
import FirebaseAuth


/// ViewModel responsible for handling **user authentication** logic using Firebase.
///
/// ### Overview
/// - Supports **sign up**, **sign in**, **sign out**, and **password reset**.
/// - Keeps authentication state in sync with Firebase using an `AuthStateDidChangeListener`.
/// - Used in ``LoginView``, ``SignUpView``, and ``ResetPasswordView``.
///
/// > Some methods and the overall structure are adapted from **lecture materials**
@MainActor
final class AuthViewModel : ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var error: String? // error message
    @Published var isAuthenticated: Bool = Auth.auth().currentUser != nil //tracks login state
    
    var userId: String? {
        Auth.auth().currentUser?.uid
    }
    
    init() {
        // Listen to Firebase auth state changes
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
        guard let self = self else { return }
            if let user = user {
                self.isAuthenticated = true
                self.email = user.email ?? ""   // 👈 keep email in sync
            } else {
                self.isAuthenticated = false
                self.email = ""
            }
        }
    }
    
    /// Handles sign up request with fire base authentication
    func signUp() async {
        error = nil
        guard !email.isEmpty, !password.isEmpty else {
            error = "Email and password cannot be empty!"
            return
        }
        
        do {
            _ = try await Auth.auth().createUser(withEmail: email, password: password)
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    /// Handles sign in request with firebase authentication
    func signIn() async {
        error = nil
        guard !email.isEmpty, !password.isEmpty else{
            error = "Email and password cannot be empty!"
            return
        }
        
        do {
            _ = try await Auth.auth().signIn(withEmail: email, password: password)
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    /// Handles sign out request with firebase authentication
    func signOut() async {
        do {
            try Auth.auth().signOut()
        } catch{
            self.error = error.localizedDescription
        }
    }
    
    
    /// Reset user password with firebase
    func resetPassword() async {
        error = nil
        guard !email.isEmpty else {
            error = "Please enter your email address first."
            return
        }

        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
            error = "Password reset email sent. Please check your inbox."
        } catch {
            self.error = error.localizedDescription
        }
    }
}
