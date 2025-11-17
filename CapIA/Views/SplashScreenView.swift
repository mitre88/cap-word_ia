//
//  SplashScreenView.swift
//  CapIA
//
//  AI Wallpapers - Beautiful animated splash screen
//

import SwiftUI

struct SplashScreenView: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotationAngle: Double = 0
    @State private var particlesVisible = false

    var body: some View {
        ZStack {
            // Animated gradient background
            AnimatedGradientBackground()

            // Floating particles
            if particlesVisible {
                FloatingParticles()
                    .transition(.opacity)
            }

            VStack(spacing: 30) {
                Spacer()

                // App logo with animation
                ZStack {
                    // Outer glow ring
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [.blue, .purple, .pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 4
                        )
                        .frame(width: 180, height: 180)
                        .blur(radius: 10)
                        .rotationEffect(.degrees(rotationAngle))

                    // Main logo container
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 160, height: 160)
                            .overlay {
                                Circle()
                                    .stroke(LiquidGlassStyle.glassBorder, lineWidth: 2)
                            }

                        // AI Brain icon
                        VStack(spacing: 8) {
                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 60))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.cyan, .blue, .purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )

                            Image(systemName: "camera.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                    .shadow(color: .blue.opacity(0.5), radius: 30, x: 0, y: 15)
                }
                .scaleEffect(scale)
                .opacity(opacity)

                // App name
                VStack(spacing: 8) {
                    Text("CapIA")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .white.opacity(0.8)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                    Text("AI Wallpapers")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                        .tracking(2)
                }
                .opacity(opacity)

                Spacer()

                // Loading indicator
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.2)

                    Text("Powered by Apple Intelligence")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
                .opacity(opacity)
                .padding(.bottom, 60)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }

            withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
                rotationAngle = 360
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation {
                    particlesVisible = true
                }
            }
        }
    }
}

#Preview {
    SplashScreenView()
}
