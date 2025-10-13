//
//  MemberPhotoSection.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 11/10/2025.
//

import SwiftUI

/// A view that handles displaying and selecting a member's profile photo.
/// Supports both **camera capture** and **photo library upload** using the `ImagePicker` component.
struct MemberPhotoSection: View {
    @Binding var selectedImage: UIImage? // store chosen photo or camera
    @State private var showImagePicker = false //controls when image picker
    @State private var useCamera = false
    var existingMember: FamilyMember?

    var body: some View {
        VStack(spacing: 8) {
            // Profile Image
            
            //if uploading imgae use it
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.purple, lineWidth: 2))
            } else if let base64 = existingMember?.imageBase64, // if edit member use base 64 image
                      let data = Data(base64Encoded: base64),
                      let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
            } else { // use normal gray
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.gray.opacity(0.5))
            }
            
            
            // chooser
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
        .sheet(isPresented: $showImagePicker) { //show sheet
            ImagePicker(sourceType: useCamera ? .camera : .photoLibrary) { image in
                selectedImage = image
            }
        }
    }
}
