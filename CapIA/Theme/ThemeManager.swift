//
//  ThemeManager.swift
//  CapIA
//
//  Liquid Glass theme system inspired by iOS modern design
//

import SwiftUI

@MainActor
class ThemeManager: ObservableObject {
    @Published var currentTheme: AppTheme = .liquidGlass

    enum AppTheme {
        case liquidGlass
    }
}

// MARK: - Liquid Glass Design System
struct LiquidGlassStyle {
    // Colors
    static let primaryGradient = LinearGradient(
        colors: [
            Color(red: 0.3, green: 0.5, blue: 1.0),
            Color(red: 0.6, green: 0.3, blue: 1.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentGradient = LinearGradient(
        colors: [
            Color(red: 1.0, green: 0.3, blue: 0.6),
            Color(red: 1.0, green: 0.6, blue: 0.3)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let glassBackground = Color.white.opacity(0.1)
    static let glassBorder = Color.white.opacity(0.2)
    static let glassHighlight = Color.white.opacity(0.3)

    // Blur effects
    static let standardBlur: CGFloat = 20
    static let heavyBlur: CGFloat = 30
    static let lightBlur: CGFloat = 10
}

// MARK: - Glass Card Modifier
struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 24
    var padding: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(LiquidGlassStyle.glassBorder, lineWidth: 1)
                    }
                    .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
            }
    }
}

// MARK: - Animated Gradient Background
struct AnimatedGradientBackground: View {
    @State private var animateGradient = false

    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.1, green: 0.1, blue: 0.3),
                Color(red: 0.2, green: 0.1, blue: 0.4),
                Color(red: 0.1, green: 0.2, blue: 0.5)
            ],
            startPoint: animateGradient ? .topLeading : .bottomLeading,
            endPoint: animateGradient ? .bottomTrailing : .topTrailing
        )
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                animateGradient.toggle()
            }
        }
    }
}

// MARK: - Glass Button Style
struct GlassButtonStyle: ButtonStyle {
    var isProminent: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background {
                if isProminent {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(LiquidGlassStyle.primaryGradient)
                        .shadow(color: Color.blue.opacity(0.3), radius: 15, x: 0, y: 8)
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(LiquidGlassStyle.glassBorder, lineWidth: 1)
                        }
                }
            }
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Floating Particles Effect
struct FloatingParticles: View {
    @State private var particles: [Particle] = []
    let particleCount = 20

    struct Particle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var size: CGFloat
        var opacity: Double
        var duration: Double
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [.white.opacity(particle.opacity), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: particle.size / 2
                            )
                        )
                        .frame(width: particle.size, height: particle.size)
                        .position(x: particle.x, y: particle.y)
                        .blur(radius: 3)
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
                animateParticles()
            }
        }
    }

    private func generateParticles(in size: CGSize) {
        particles = (0..<particleCount).map { _ in
            Particle(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 20...60),
                opacity: Double.random(in: 0.1...0.3),
                duration: Double.random(in: 8...15)
            )
        }
    }

    private func animateParticles() {
        for index in particles.indices {
            withAnimation(
                .linear(duration: particles[index].duration)
                .repeatForever(autoreverses: false)
            ) {
                particles[index].y -= 1000
            }
        }
    }
}

// MARK: - View Extensions
extension View {
    func glassCard(cornerRadius: CGFloat = 24, padding: CGFloat = 20) -> some View {
        self.modifier(GlassCard(cornerRadius: cornerRadius, padding: padding))
    }

    func glassButtonStyle(isProminent: Bool = false) -> some View {
        self.buttonStyle(GlassButtonStyle(isProminent: isProminent))
    }
}
