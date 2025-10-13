//
//  LoginView.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 24/9/2025.
//

import SwiftUI

/// View for login, uses ``AuthViewModel`` to authenticate login.
/// ### Overview
/// - Email Field
/// - Password Field
/// - Error message "Only displayed when error occured'
/// - Sign in button
struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    
    @State private var showResetPassword = false
    @State private var showSignUp = false
    
    var body: some View {
        VStack(spacing: 20) {
            (
                Text("Macro")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.black)
                + Text("Mate")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.blue)
            )
            .shadow(radius:10)
            .padding(.bottom, 12)
            
            VStack(alignment: .leading, spacing: 10){
                Text("Login to your account")
                    .font(.system(size: 18))
                    .foregroundColor(.black)
                    .padding()
                
                TextField("Email", text: $authVM.email)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .autocapitalization(.none)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 5)
                    .shadow(radius:2)
                SecureField("Pasword", text: $authVM.password)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .autocapitalization(.none)
                    .padding(.horizontal, 20)
                    .shadow(radius: 2)
                
                if let error = authVM.error{
                    Text(error)
                        .foregroundColor(.red)
                        .font(.subheadline)
                        .padding(.top, 8)
                        .padding(.leading, 20)
                }
                
                
                Button(action:{
                    Task {await authVM.signIn()}
                }){
                    Text("Sign In")
                        .frame(maxWidth: .infinity)
                        .font(.system(size: 18, weight: .semibold))
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.top, 10)
                        .padding(.horizontal, 20)
                }
                
                Button("Forgot Password?") {
                    showResetPassword.toggle()
                }
                .font(.subheadline)
                .foregroundColor(.blue)
                .padding(.top, 6)
                .sheet(isPresented: $showResetPassword) {
                    ResetPasswordView().environmentObject(authVM)
                }
            }
            .padding(.horizontal, 18)
            
            Spacer()
            
            HStack{
                Text("Don't have an account?")
                    .foregroundColor(.gray)
                Button("Sign Up"){
                    showSignUp.toggle()
                }
                .foregroundColor(.blue)
            }
            .font(.subheadline)
            .padding(.bottom, 20)
            .sheet(isPresented: $showSignUp){
                SignUpView().environmentObject(authVM)
            }
        }
        .padding(.top, 150)
    }
}


#Preview {
    LoginView().environmentObject(AuthViewModel())
}
