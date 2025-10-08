//
//  MembersPlannerHeader.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 9/10/2025.
//

import SwiftUI

struct MembersPlannerHeader: View {
    var days: [Date]
    @Binding var selectedDateIndex: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(days.indices, id: \.self) { index in
                    let date = days[index]
                    VStack(spacing: 0) {
                        Text(dayNumber(for: date))
                            .font(.headline)
                            .frame(width: 32, height: 32)
                        Text(shortWeekday(for: date))
                            .font(.caption)
                    }
                    .frame(width: 44, height: 40)
                    .padding(5)
                    .background(selectedDateIndex == index ? Color.blue : Color.clear)
                    .foregroundColor(selectedDateIndex == index ? .white : .black)
                    .cornerRadius(10)
                    .onTapGesture { selectedDateIndex = index }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(11)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(25)
        .padding(.horizontal)
        .padding(.top, 15)
    }

    private func shortWeekday(for date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "E"; return f.string(from: date)
    }
    private func dayNumber(for date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d"; return f.string(from: date)
    }
}

