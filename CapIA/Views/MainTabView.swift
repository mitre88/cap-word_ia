//
//  MainTabView.swift
//  CapIA
//
//  Main navigation with custom tab bar
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @Namespace private var animation

    var body: some View {
        ZStack(alignment: .bottom) {
            // Background
            AnimatedGradientBackground()

            // Content
            TabView(selection: $selectedTab) {
                CameraView()
                    .tag(0)

                CollectionView()
                    .tag(1)

                FlashcardsView()
                    .tag(2)

                ProfileView()
                    .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab, namespace: animation)
                .padding(.bottom, 20)
                .padding(.horizontal)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    var namespace: Namespace.ID

    private let tabs: [TabItem] = [
        TabItem(icon: "camera.fill", title: "Capture"),
        TabItem(icon: "photo.stack.fill", title: "Collection"),
        TabItem(icon: "rectangle.stack.fill", title: "Practice"),
        TabItem(icon: "person.fill", title: "Profile")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { index in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = index
                    }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: tabs[index].icon)
                            .font(.system(size: selectedTab == index ? 24 : 20))
                            .foregroundStyle(
                                selectedTab == index ?
                                    LinearGradient(colors: [.cyan, .blue], startPoint: .top, endPoint: .bottom) :
                                    LinearGradient(colors: [.white.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                            )

                        Text(tabs[index].title)
                            .font(.caption2)
                            .foregroundColor(selectedTab == index ? .white : .white.opacity(0.6))

                        if selectedTab == index {
                            Capsule()
                                .fill(LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing))
                                .frame(width: 30, height: 3)
                                .matchedGeometryEffect(id: "tab", in: namespace)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background {
            RoundedRectangle(cornerRadius: 25)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(LiquidGlassStyle.glassBorder, lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
        }
    }
}

struct TabItem {
    let icon: String
    let title: String
}

#Preview {
    MainTabView()
        .environmentObject(AppState())
        .environmentObject(ThemeManager())
}
