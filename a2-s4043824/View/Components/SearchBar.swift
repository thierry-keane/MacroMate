//
//  SearchBar.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 9/10/2025.
//

import SwiftUI


/// Reuseable search bar with ``placeholder`` & it's action (``onSearch``)
/// used in ``Members_Food``, 
struct SearchBar: View {
    var placeholder: String
    @Binding var text: String
    var onSearch: (String) async -> Void
    
    @State private var searchTask: Task<Void, Never>? = nil
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField(placeholder, text: $text)
                .textFieldStyle(PlainTextFieldStyle())
                .onChange(of: text) { newValue in
                    searchTask?.cancel()
                    searchTask = Task {
                        try? await Task.sleep(nanoseconds: 500_000_000) // wait for user to finish type
                        guard !Task.isCancelled else { return }
                        await onSearch(newValue)
                    }
                }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}
