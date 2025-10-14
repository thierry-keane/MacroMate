//
//  EditMember.swift
//  a1-s4043824
//
//  Created by Thierry Keane on 27/8/2025.
//

import SwiftUI


/// A form view that allows users to **add or edit a family member’s profile**.
/// - Uses ``FamilyViewModel`` for CRUD operations.
/// - Dynamically switches between *Add Mode* and *Edit Mode* based on ``isEditMode``.
/// - Displays validation errors and supports image upload through ``MemberPhotoSection``.
struct EditMember: View {
    @EnvironmentObject var familyVM: FamilyViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss

    // MARK: - Form States
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var height = ""
    @State private var weight = ""
    @State private var birthDate = Date()
    @State private var gender: Gender = .Male
    @State private var selectedImage: UIImage? = nil
    
    /// Determines if the form edits an existing member
    var isEditMode: Bool = false
    /// Pre-filled member data (only used when editing)
    var existingMember: FamilyMember?
    
    init(isEditMode: Bool = false, existingMember: FamilyMember? = nil) {
        self.isEditMode = isEditMode
        self.existingMember = existingMember
        // pre fill the form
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
            VStack(spacing: 20) {
                MemberPhotoSection(selectedImage: $selectedImage, existingMember: existingMember)

                MemberFormSection(
                    firstName: $firstName,
                    lastName: $lastName,
                    birthDate: $birthDate,
                    gender: $gender,
                    height: $height,
                    weight: $weight
                )
                
                if let error = familyVM.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.subheadline)
                        .padding(.horizontal)
                }
                
                ConfirmButton(isEditMode: isEditMode) {
                    Task { await saveMember() }
                }
            }
            .padding(25)
        }
        .navigationBarBackButtonHidden(true)
        .navigationTitle(isEditMode ? "Edit Member" : "Add Member")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.black)
                }
            }
            if isEditMode, let member = existingMember { // delete button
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
                    }
                }
            }
        }
    }

    
    /// Handles both add and edit actions.
    /// Validates inputs, updates Firestore, and uploads profile image if provided.
    @MainActor
    private func saveMember() async {
        
        if let error = familyVM.validateMemberInput(
            firstName: firstName,
            lastName: lastName,
            height: height,
            weight: weight,
            birthDate: birthDate
        ) {
            familyVM.errorMessage = error
            return
        }
        guard let h = Int(height), let w = Int(weight) else { return }

        if isEditMode, let member = existingMember, let memberId = member.id {
            var updated = member
            updated.firstName = firstName
            updated.lastName = lastName
            updated.height = h
            updated.weight = w
            updated.gender = gender
            updated.birthDate = birthDate

            await familyVM.updateMember(updated)

            if let image = selectedImage {
                Task.detached {
                    await familyVM.uploadMemberImageAsBase64(image, for: memberId)
                }
            }
            dismiss()
            return
        }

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
            if let newId = await familyVM.addMember(newMember),
               let image = selectedImage {
                Task.detached {
                    await familyVM.uploadMemberImageAsBase64(image, for: newId)
                }
            }
            dismiss()
        }
    }
}

#Preview {
    EditMember(isEditMode: true)
        .environmentObject(FamilyViewModel())
        .environmentObject(AuthViewModel())
}
