//
//  CircularProgressView.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 29/9/2025.
//

import SwiftUI

/// Circular progress bar with smooth animation and percentage text of calories
struct CircularProgressView: View {
    /// the progres ratio
    var progress: Double

    @State private var animatedProgress: Double = 0 //internal state for animation purposes
    
    /// Clamp progress between 0 and 1 to avoid out-of-bounds warnings
    private var safeProgress: Double {
        min(max(progress, 0), 1)
    }
    
    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 12)
            
            // Animated progress ring
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    LinearGradient(colors: [.blue, .cyan],
                                   startPoint: .bottom,
                                   endPoint: .top),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 1.0), value: animatedProgress)
            
            // Text label
            Text("\(Int(animatedProgress * 100))%")
                .font(.title2)
                .bold()
        }
        .frame(width: 110, height: 110)
        .onAppear {
            // reset ring when view appears
            animatedProgress = 0
            withAnimation(.easeOut(duration: 1.0)) {
                animatedProgress = safeProgress
            }
        }
    }
}

#Preview {
    CircularProgressView(progress: 0.75)
}
