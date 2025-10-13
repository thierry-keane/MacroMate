//
//  ConfirmButton.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 11/10/2025.
//

import SwiftUI

/// ``EditMember`` confirmation button either update or add member.
struct ConfirmButton: View {
    var isEditMode: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(isEditMode ? "Update" : "Add Member")
                .frame(maxWidth: .infinity)
                .font(.system(size: 18, weight: .semibold))
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
        }
        .padding(.top, 40)
    }
}
