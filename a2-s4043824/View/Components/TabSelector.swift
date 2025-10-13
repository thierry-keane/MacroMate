//
//  TabSelector.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 9/10/2025.
//

import SwiftUI

/// Reuseable tab selector, to navigate between tabs.
/// used in ``Members_Home`` & ``Members_Food``
struct TabSelector: View {
    var tabs: [String]
    @Binding var selectedTab: String
    
    var body: some View {
        HStack {
            ForEach(tabs, id: \.self) { tab in
                Button(action: { selectedTab = tab }) {
                    Text(tab)
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: 35)
                        .foregroundColor(selectedTab == tab ? .white : .black)
                        .background(selectedTab == tab ? Color.blue : Color.clear)
                        .cornerRadius(20)
                }
            }
        }
        .padding(6)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(25)
        .padding(.horizontal)
        .frame(maxWidth: .infinity)
        .padding(.top, 3)
    }
}
