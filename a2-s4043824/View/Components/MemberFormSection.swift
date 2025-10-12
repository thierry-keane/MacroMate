//
//  MemberFormSection.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 11/10/2025.
//

import SwiftUI

struct MemberFormSection: View {
    @Binding var firstName: String
    @Binding var lastName: String
    @Binding var birthDate: Date
    @Binding var gender: Gender
    @Binding var height: String
    @Binding var weight: String

    var body: some View {
        Group {
            // First & Last Name
            VStack(alignment: .leading, spacing: 12) {
                labeledTextField(title: "First Name", text: $firstName)
                labeledTextField(title: "Last Name", text: $lastName)
            }

            // Birth Date
            VStack(alignment: .leading, spacing: 4) {
                Text("Birth Date")
                    .font(.system(size: 18, weight: .medium))
                DatePicker("", selection: $birthDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .labelsHidden()
                    .padding(10)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3))
                    )
            }

            // Gender
            VStack(alignment: .leading, spacing: 4) {
                Text("Gender")
                    .font(.system(size: 18, weight: .medium))
                Picker("Select Gender", selection: $gender) {
                    ForEach(Gender.allCases, id: \.self) { g in
                        Text(g.rawValue.capitalized).tag(g)
                    }
                }
                .pickerStyle(.menu)
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3))
                )
            }

            // Weight & Height
            HStack(spacing: 16) {
                labeledUnitField(title: "Weight", text: $weight, unit: "kg")
                labeledUnitField(title: "Height", text: $height, unit: "cm")
            }
        }
    }

    private func labeledTextField(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 18, weight: .medium))
            TextField("", text: text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
        }
    }

    private func labeledUnitField(title: String, text: Binding<String>, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 18, weight: .medium))
            HStack {
                TextField("", text: text)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .keyboardType(.numberPad)
                Text(unit)
                    .foregroundColor(.gray)
            }
        }
    }
}
