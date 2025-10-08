//
//  CircularProgressView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 29/9/2025.
//

import SwiftUI

/// Circular progress bar with percentage text inside
struct CircularProgressView: View {
    var progress: Double
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 12)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.blue, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int(progress * 100))%")
                .font(.title2)
                .bold()
        }
        .frame(width: 110, height: 110)
    }
}
