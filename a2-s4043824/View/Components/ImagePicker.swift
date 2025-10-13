//
//  ImagePicker.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 11/10/2025.
//

import SwiftUI
import UIKit

/// Lets the user pick or take a photo using the camera or photo library.
/// This view is a bridge between SwiftUI and UIKit’s ``UIImagePickerController``.
/// It’s used when the user wants to upload or select a profile picture.
struct ImagePicker: UIViewControllerRepresentable {
    typealias UIViewControllerType = UIImagePickerController

    /// The source type for the picker — can be `.camera` or `.photoLibrary`
    var sourceType: UIImagePickerController.SourceType = .photoLibrary

    /// A function that gets called when the user has picked an image
    var onImagePicked: (UIImage) -> Void

    /// Connects the UIKit delegate methods back to SwiftUI
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    // MARK: - Create the UIKit image picker
    func makeUIViewController(context: Context) -> UIViewControllerType {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator  // Handles user actions

        // If the chosen source (camera or library) isn’t available (e.g. simulator), fallback
        if UIImagePickerController.isSourceTypeAvailable(sourceType) {
            picker.sourceType = sourceType
        } else {
            picker.sourceType = .photoLibrary
        }

        picker.allowsEditing = false  // user can’t crop before selection
        return picker
    }

    // This is required by protocol but we don’t need it here
    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
        // Nothing to update while picker is open
    }
}

// MARK: - Coordinator (acts as delegate between UIKit and SwiftUI)
extension ImagePicker {
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        // Called when user taps “Cancel”
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
            print("User cancelled image selection.")
        }

        // Called when user finishes picking an image
        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]
        ) {
            // Try to get the selected image
            if let image = info[.originalImage] as? UIImage {
                parent.onImagePicked(image) // Pass image back to SwiftUI
                UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil) // Optionally save to gallery
            }
            picker.dismiss(animated: true) // Close picker
        }
    }
}
