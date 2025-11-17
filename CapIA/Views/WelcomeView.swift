//
//  WelcomeView.swift
//  CapIA
//
//  Beautiful onboarding experience
//

import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0
    @State private var selectedLanguage: Language = .spanish
    @State private var showLanguageSelection = false

    private let features: [OnboardingFeature] = [
        OnboardingFeature(
            icon: "camera.viewfinder",
            title: "Snap & Learn",
            description: "Point your camera at any object and instantly learn its name in your target language",
            gradient: [.blue, .cyan]
        ),
        OnboardingFeature(
            icon: "sparkles",
            title: "Apple Intelligence",
            description: "Powered by on-device AI for instant object recognition and translations",
            gradient: [.purple, .pink]
        ),
        OnboardingFeature(
            icon: "photo.stack",
            title: "Interactive Stickers",
            description: "Transform photos into fun, interactive stickers with real-world sounds",
            gradient: [.orange, .red]
        ),
        OnboardingFeature(
            icon: "brain.head.profile",
            title: "Smart Flashcards",
            description: "Practice with AI-powered flashcards that adapt to your learning pace",
            gradient: [.green, .mint]
        )
    ]

    var body: some View {
        ZStack {
            AnimatedGradientBackground()

            VStack(spacing: 0) {
                // Page indicator
                HStack(spacing: 8) {
                    ForEach(0..<features.count, id: \.self) { index in
                        Capsule()
                            .fill(currentPage == index ? Color.white : Color.white.opacity(0.3))
                            .frame(width: currentPage == index ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.top, 60)

                // Feature pages
                TabView(selection: $currentPage) {
                    ForEach(0..<features.count, id: \.self) { index in
                        FeaturePageView(feature: features[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Bottom section
                VStack(spacing: 20) {
                    if currentPage == features.count - 1 {
                        // Language selection button
                        Button {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                showLanguageSelection = true
                            }
                        } label: {
                            HStack {
                                Text("Select Language")
                                    .font(.headline)
                                    .foregroundColor(.white)

                                Spacer()

                                Text("\(selectedLanguage.flag) \(selectedLanguage.displayName)")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))

                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        .glassButtonStyle()
                        .padding(.horizontal, 30)

                        // Get started button
                        Button {
                            appState.setLanguage(selectedLanguage)
                            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                appState.completeOnboarding()
                            }
                        } label: {
                            HStack {
                                Text("Get Started")
                                    .font(.headline)
                                    .foregroundColor(.white)

                                Image(systemName: "arrow.right")
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .glassButtonStyle(isProminent: true)
                        .padding(.horizontal, 30)
                    } else {
                        Button {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                currentPage = features.count - 1
                            }
                        } label: {
                            Text("Skip")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.bottom, 20)
                    }
                }
                .padding(.bottom, 40)
            }

            // Language selection sheet
            if showLanguageSelection {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        withAnimation {
                            showLanguageSelection = false
                        }
                    }

                VStack(spacing: 0) {
                    Spacer()

                    VStack(spacing: 20) {
                        // Header
                        HStack {
                            Text("Choose Your Language")
                                .font(.title2.bold())
                                .foregroundColor(.white)

                            Spacer()

                            Button {
                                withAnimation {
                                    showLanguageSelection = false
                                }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top)

                        // Language list
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(Language.allCases) { language in
                                    Button {
                                        selectedLanguage = language
                                        withAnimation(.spring(response: 0.3)) {
                                            showLanguageSelection = false
                                        }
                                    } label: {
                                        HStack {
                                            Text(language.flag)
                                                .font(.title)

                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(language.displayName)
                                                    .font(.headline)
                                                    .foregroundColor(.white)

                                                Text(language.nativeName)
                                                    .font(.subheadline)
                                                    .foregroundColor(.white.opacity(0.6))
                                            }

                                            Spacer()

                                            if selectedLanguage == language {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundColor(.green)
                                                    .font(.title3)
                                            }
                                        }
                                        .padding()
                                        .background {
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(selectedLanguage == language ?
                                                    .ultraThinMaterial.opacity(0.8) :
                                                    .ultraThinMaterial.opacity(0.5))
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        .frame(maxHeight: 500)
                    }
                    .padding()
                    .background {
                        RoundedRectangle(cornerRadius: 30)
                            .fill(.ultraThickMaterial)
                    }
                    .padding()
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
}

// MARK: - Supporting Views
struct FeaturePageView: View {
    let feature: OnboardingFeature

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            // Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: feature.gradient.map { $0.opacity(0.3) },
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 200, height: 200)
                    .blur(radius: 30)

                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 160, height: 160)

                    Image(systemName: feature.icon)
                        .font(.system(size: 70))
                        .foregroundStyle(
                            LinearGradient(
                                colors: feature.gradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .shadow(color: feature.gradient.first?.opacity(0.5) ?? .clear, radius: 30, x: 0, y: 15)
            }

            // Text content
            VStack(spacing: 16) {
                Text(feature.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text(feature.description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            Spacer()
        }
    }
}

struct OnboardingFeature {
    let icon: String
    let title: String
    let description: String
    let gradient: [Color]
}

#Preview {
    WelcomeView()
        .environmentObject(AppState())
}
