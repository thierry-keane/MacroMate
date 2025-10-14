//
//  ResetPasswordView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 14/10/2025.
//

import SwiftUI

struct ResetPasswordView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Reset Password")
                .font(.title2.bold())
            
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
