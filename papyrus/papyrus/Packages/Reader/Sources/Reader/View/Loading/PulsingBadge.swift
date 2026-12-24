//
//  PulsingBadge.swift
//  Reader
//

import SwiftUI

struct PulsingBadge: View {
    let icon: String
    let iconSize: CGFloat
    let iconColor: Color
    let gradient: [Color]
    let diameter: CGFloat
    let pulseScale: CGFloat
    let pulseDuration: Double
    @State private var isPulsing = false

    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: diameter, height: diameter)
                .scaleEffect(isPulsing ? pulseScale : 1)
                .overlay(
                    Circle()
                        .stroke(Color(red: 0.5, green: 0.35, blue: 0.2).opacity(0.3), lineWidth: 1)
                )

            Image(systemName: icon)
                .font(.system(size: iconSize, weight: .medium))
                .foregroundColor(iconColor)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: pulseDuration).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }
}
