//
//  ResetPasswordView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 14/10/2025.
//

import SwiftUI

/// A simple password reset screen where users can request a reset link via email.
/// - Integrates with ``AuthViewModel`` to trigger Firebase reset logic.
/// - Displays any returned error messages and provides a back navigation button.
///
/// ### Usage
/// Appears from the login page when the user taps **"Forgot Password?"**.
/// The screen calls ``authVM.resetPassword()`` async to send a reset email.
struct ResetPasswordView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            Text("Reset Password")
                .font(.title2.bold())
            
            //email text field
            TextField("Enter your email", text: $authVM.email)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            
            if let error = authVM.error {
                Text(error)
                    .foregroundColor(.red)
                    .font(.subheadline)
            }
            
            Button("Send Reset Link") {
                Task { await authVM.resetPassword() }
            }
            .buttonStyle(.borderedProminent)
            .padding()
            
            Button("Back") {
                dismiss()
            }
            .padding()
        }
        .padding()
    }
}
