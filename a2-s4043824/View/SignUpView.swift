//
//  SignInView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 26/9/2025.
//

import SwiftUI

/// View for signing up page, uses ``AuthViewModel`` to authenticate sign up.
/// ### Overview
/// - Email field
/// - Password field
/// - Password confirmation field
/// - Error message "Only displayed when error occured'
/// - Sign up button
struct SignUpView: View{
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    /// variable to check if confimation password and password match
    @State private var confirmPasword: String = ""
    
    /// bool var  to show succes alert
    @State private var showSuccess: Bool = false
    
    var body: some View{
        VStack(spacing: 20){ // logo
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
                Text("Create your new account")
                    .font(.system(size: 18))
                    .foregroundColor(.black)
                    .padding()
                
                // form fields
                TextField("Email", text: $authVM.email)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 5)
                    .shadow(radius:2)
                
                SecureField("Pasword", text: $authVM.password)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .autocapitalization(.none)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 5)
                    .shadow(radius: 2)
                
                SecureField("Confirm Pasword", text: $confirmPasword)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .autocapitalization(.none)
                    .padding(.horizontal, 20)
                    .shadow(radius: 2)
                
                if let error = authVM.error{ //if error
                    Text(error)
                        .foregroundColor(.red)
                        .font(.subheadline)
                        .padding(.top, 8)
                        .padding(.leading, 20)
                }
                
                Button(action:{
                    guard authVM.password == confirmPasword else{
                        authVM.error = "Password do not match!"
                        return
                    }
                    Task{
                        await authVM.signUp()
                        if authVM.isAuthenticated{
                            showSuccess = true
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5){
                                dismiss()
                            }
                        }
                    }
                }){
                    Text("Sign Up")
                        .frame(maxWidth: .infinity)
                        .font(.system(size: 18, weight: .semibold))
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.top, 10)
                        .padding(.horizontal, 20)
                }
                
                .alert("Success", isPresented: $showSuccess){ // confirmation button
                    Button("OK"){ dismiss() }
                } message: {
                    Text("Your account has been created successfully!")
                }
            }
            .padding(.horizontal, 18)
            
            Spacer()
            
            HStack{
                Text("Already have an account?")
                    .foregroundColor(.gray)
                Button("Sign In"){ //  go to login view
                    dismiss()
                }
                .foregroundColor(.blue)
            }
            .font(.subheadline)
            .padding(.bottom, 18)
        }
        .padding(.top, 120)
        
    }
}

#Preview {
    SignUpView().environmentObject(AuthViewModel())
}
