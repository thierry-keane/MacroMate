//
//  MemberAvatarView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 11/10/2025.
//

import SwiftUI

/// Displays a circular avatar for a family member.
/// If `imageURL` exists, shows the remote image; otherwise shows initials.
struct MemberAvatarView: View {
    let member: FamilyMember
    let size: CGFloat

    init(member: FamilyMember, size: CGFloat = 50) {
        self.member = member
        self.size = size
    }

    var body: some View {
        if let urlString = member.imageBase64,
           let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: size, height: size)
                case .success(let image):
                    image.resizable()
                        .scaledToFill()
                        .frame(width: size, height: size)
                        .clipShape(Circle())
                case .failure(_):
                    placeholder
                @unknown default:
                    placeholder
                }
            }
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        Circle()
            .fill(Color.purple.opacity(0.2))
            .frame(width: size, height: size)
            .overlay(
                Text(String(member.firstName.prefix(1)))
                    .font(.headline)
                    .foregroundColor(.purple)
            )
    }
}
