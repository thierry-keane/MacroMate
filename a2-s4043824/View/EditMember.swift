//
//  Add Member.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 27/8/2025.
//

import SwiftUI

///
/// View page that display adding member / edit member page
/// calls ``updateMember``  and ``addMember`` from ``FamilyViewModel`` to either add or update member.
/// ### Overview
/// - Displays text field for each variable for ``FamilyMember``
/// - Delete button to delete specific member  use ``FamilyViewModel``'s deleteMember

struct EditMember: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    //State variables for form fields
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var height = ""
    @State private var weight = ""
    @State private var birthDate = Date()
    @State private var gender: Gender = .Male
    
    var isEditMode: Bool = false
    var existingMember: FamilyMember?
    
    /// Check if user is editing member or adding new member
    /// - Parameters:
    ///   - isEditMode: if true, user is editing existing ``FamilyMember``, if false user is adding new member.
    ///   - existingMember: Exisiting ``FamilyMember`` object to be edited.
    init(isEditMode: Bool = false, existingMember: FamilyMember? = nil) {
        self.isEditMode = isEditMode
        self.existingMember = existingMember

        if let member = existingMember {
            _firstName = State(initialValue: member.firstName)
            _lastName = State(initialValue: member.lastName)
            _height = State(initialValue: "\(member.height)")
            _weight = State(initialValue: "\(member.weight)")
            _birthDate = State(initialValue: member.birthDate)
            _gender = State(initialValue: member.gender)
        }
    }
    
    var body: some View {
        ScrollView{
            VStack(spacing: 15) {
                
                // New Member photo (Implement later)
                VStack(spacing: 8){
                    if isEditMode, let member = existingMember {
                        // Purple circle with prefix
                        Circle()
                            .fill(Color.purple.opacity(0.2))
                            .frame(width: 70, height: 70)
                            .overlay(
                                Text(String(member.firstName.prefix(1)))
                                    .font(.title)
                                    .foregroundColor(.purple)
                            )
                    } else {
                        // Default person icon for new member
                        Image(systemName: "person")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 50, maxHeight: 50)
                            .foregroundColor(.gray.opacity(0.5))
                            .padding()
                        
                        }
                    NavigationLink(destination: Text("Upload Photos(to be implemented)")
                        .navigationTitle("Upload Photo")){
                            Text("Upload Photo")
                                .font(.caption)
                                .foregroundColor(.blue)
                    }
                }
                .padding(.top, 5)
                
                
                //Form Fields
                Group{
                    //First Name
                    VStack(alignment: .leading, spacing: 4){
                        Text("First Name")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.black)
                        TextField("", text: $firstName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(5)
                            .textInputAutocapitalization(.never)
                            .disableAutocorrection(true)
                    }
                    
                    //Last Name
                    VStack(alignment: .leading, spacing: 4){
                        Text("Last Name")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.black)
                        TextField("", text: $lastName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(5)
                            .textInputAutocapitalization(.never)
                            .disableAutocorrection(true)
                    }
                    
                    //Birthdate
                    VStack(alignment: .leading, spacing: 4){
                        Text("Birth Date")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.black)
                        DatePicker("", selection: $birthDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .padding(5)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                            )
                    }
                    
                    //Gender
                    VStack(alignment: .leading, spacing: 4){
                        Text("Gender")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.black)
                        Picker("Select Gender", selection: $gender){
                            ForEach(Gender.allCases, id: \.self){ g in
                                Text(g.rawValue.capitalized).tag(g)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .pickerStyle(.menu)
                        .padding(5)
                        .labelsHidden()
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                    }
                }
                
                //Weight & Height
                HStack(spacing: 16){
                    
                    //Weight
                    VStack(alignment: .leading, spacing: 4){
                        Text("Weight")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.black)
                        HStack{
                            TextField("", text: $weight)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.numberPad)
                                .padding(5)
                            Text("kg")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    // Height
                    VStack(alignment: .leading, spacing: 4){
                        Text("Height")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.black)
                        HStack{
                            TextField("", text: $height)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.numberPad)
                                .padding(5)
                            Text("cm")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                    
                Spacer()
                
                //confirm button
                Button(action: {
                    // save logic
                    guard let h = Int(height), let w = Int(weight) else { return }
                    Task{
                        if isEditMode, let member = existingMember{ // modify member
                            // Update member
                            let updated = FamilyMember(
                                id: member.id,
                                accountId: member.accountId,
                                firstName: firstName,
                                lastName: lastName,
                                height: h,
                                weight: w,
                                gender: gender,
                                birthDate: birthDate
                            )
                            await familyVM.updateMember(updated)
                            
                        } else{
                            if let accountId = authVM.userId {
                                let newMember = FamilyMember(
                                    accountId: accountId,
                                    firstName: firstName,
                                    lastName: lastName,
                                    height: h,
                                    weight: w,
                                    gender: gender,
                                    birthDate: birthDate
                                )
                                await familyVM.addMember(newMember)
                            }
                        }
                        dismiss()
                    }
                }){
                    Text(isEditMode ? "Update" : "Add Member")
                        .frame(maxWidth: .infinity)
                        .font(.system(size: 18, weight: .semibold))
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(5)
                }
                .padding(.top, 40)
            }
            .padding(25)
        }
        .navigationBarBackButtonHidden(true)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar{
            ToolbarItem(placement: .navigationBarLeading){
                Button(action: {
                    dismiss()
                }){
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.black)
                }
            }
            
            if isEditMode, let member = existingMember {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(role: .destructive) {
                        Task{
                            await familyVM.deleteMember(member)
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.red)
                            .padding()
                    }
                }
            }
        }
    }
}

#Preview {
    EditMember(isEditMode: false)
        .environmentObject(FamilyViewModel())
        .environmentObject(AuthViewModel())
}
