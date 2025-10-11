//
//  EditMember.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 27/8/2025.
//

import SwiftUI

///
/// View page that displays adding/editing a member.
/// Calls `updateMember` and `addMember` from `FamilyViewModel` to either add or update a member.
///
struct EditMember: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    // MARK: - Form Fields
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var height = ""
    @State private var weight = ""
    @State private var birthDate = Date()
    @State private var gender: Gender = .Male
    
    // MARK: - Image Picker
    @State private var selectedImage: UIImage? = nil
    @State private var showImagePicker = false
    @State private var useCamera = false
    
    var isEditMode: Bool = false
    var existingMember: FamilyMember?
    
    // MARK: - Initializer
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
    
    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 15) {
                
                // MARK: - Member Photo
                VStack(spacing: 8) {
                    if let image = selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.purple, lineWidth: 2))
                    } else if let base64 = existingMember?.imageBase64,
                              let data = Data(base64Encoded: base64),
                              let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)
                            .foregroundColor(.gray.opacity(0.5))
                    }


                    HStack {
                        Button("Upload from Library") {
                            useCamera = false
                            showImagePicker = true
                        }
                        .buttonStyle(.bordered)
                        
                        Button("Take Photo") {
                            useCamera = true
                            showImagePicker = true
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .sheet(isPresented: $showImagePicker) {
                    ImagePicker(sourceType: useCamera ? .camera : .photoLibrary) { image in
                        selectedImage = image
                    }
                }
                .padding(.top, 5)
                
                // MARK: - Form Fields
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
                
                // MARK: - Confirm Button
                Button {
                    Task { await saveMember() }
                } label: {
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
        .navigationTitle(isEditMode ? "Edit Member" : "Add Member")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.black)
                }
            }
            
            if isEditMode, let member = existingMember {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(role: .destructive) {
                        Task {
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
    
    // MARK: - Helper Function
    @MainActor
    private func saveMember() async {
        guard let h = Int(height), let w = Int(weight) else { return }

        if isEditMode, let member = existingMember, let memberId = member.id {
            // Update existing member
            var updated = member
            updated.firstName = firstName
            updated.lastName = lastName
            updated.height = h
            updated.weight = w
            updated.gender = gender
            updated.birthDate = birthDate

            // Update Firestore fields
            await familyVM.updateMember(updated)

            // If a new image is selected, overwrite the Base64 image
            if let image = selectedImage {
                Task.detached{
                    await familyVM.uploadMemberImageAsBase64(image, for: memberId)
                }
            }

            // Dismiss immediately after update
            dismiss()
            return

        } else if let accountId = authVM.userId {
            // Create new member (Add)
            let newMember = FamilyMember(
                accountId: accountId,
                firstName: firstName,
                lastName: lastName,
                height: h,
                weight: w,
                gender: gender,
                birthDate: birthDate
            )

            if let newId = await familyVM.addMember(newMember) {
                if let image = selectedImage {
                    Task.detached{
                        await familyVM.uploadMemberImageAsBase64(image, for: newId)
                    }
                }
            }

            // Dismiss after creation
            dismiss()
        }
    }



}

#Preview {
    EditMember(isEditMode: false)
        .environmentObject(FamilyViewModel())
        .environmentObject(AuthViewModel())
}

