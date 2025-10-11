//
//  ImagePicker.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 11/10/2025.
//

import SwiftUI
import UIKit

/// A bridge between SwiftUI and UIKit for capturing or selecting photos.
/// Built using the same structure as the lecture’s `CameraView`,
/// but extended to support both camera and photo library + completion callback.
struct ImagePicker: UIViewControllerRepresentable {
    typealias UIViewControllerType = UIImagePickerController

    /// The source type: `.camera` or `.photoLibrary`
    var sourceType: UIImagePickerController.SourceType = .photoLibrary

    /// Completion handler that returns the selected image
    var onImagePicked: (UIImage) -> Void

    /// Coordinator handles delegate callbacks
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIViewControllerType {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator

        // Check if source type is available (e.g. camera not available on simulator)
        if UIImagePickerController.isSourceTypeAvailable(sourceType) {
            picker.sourceType = sourceType
        } else {
            picker.sourceType = .photoLibrary
        }

        picker.allowsEditing = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
        // nothing to update
    }
}

// MARK: - Coordinator
extension ImagePicker {
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
            print("User cancelled image selection.")
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]
        ) {
            if let image = info[.originalImage] as? UIImage {
                parent.onImagePicked(image)
                UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            }
            picker.dismiss(animated: true)
        }
    }
}
