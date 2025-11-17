//
//  ProfileView.swift
//  CapIA
//
//  User profile and settings
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @State private var showLanguagePicker = false

    private var stats: LearningStats {
        calculateStats()
    }

    var body: some View {
        ZStack {
            AnimatedGradientBackground()

            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 20) {
                        // Avatar
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.cyan, .blue],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 100, height: 100)

                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                        }
                        .shadow(color: .blue.opacity(0.5), radius: 20, x: 0, y: 10)

                        VStack(spacing: 8) {
                            Text("Language Learner")
                                .font(.title2.bold())
                                .foregroundColor(.white)

                            Text("Learning \(appState.selectedLanguage.displayName)")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .padding(.top, 60)

                    // Stats grid
                    VStack(spacing: 16) {
                        HStack(spacing: 16) {
                            StatCard(
                                title: "Total Words",
                                value: "\(stats.totalWords)",
                                icon: "text.book.closed.fill",
                                color: .blue
                            )

                            StatCard(
                                title: "Mastered",
                                value: "\(stats.masteredWords)",
                                icon: "star.fill",
                                color: .yellow
                            )
                        }

                        HStack(spacing: 16) {
                            StatCard(
                                title: "This Week",
                                value: "\(stats.wordsThisWeek)",
                                icon: "calendar",
                                color: .green
                            )

                            StatCard(
                                title: "Streak",
                                value: "\(stats.streakDays)d",
                                icon: "flame.fill",
                                color: .orange
                            )
                        }
                    }
                    .padding(.horizontal)

                    // Settings
                    VStack(spacing: 0) {
                        SettingsRow(
                            icon: "globe",
                            title: "Learning Language",
                            value: "\(appState.selectedLanguage.flag) \(appState.selectedLanguage.displayName)",
                            action: {
                                showLanguagePicker = true
                            }
                        )

                        Divider()
                            .background(Color.white.opacity(0.1))
                            .padding(.leading, 60)

                        SettingsRow(
                            icon: "speaker.wave.3.fill",
                            title: "Sound Effects",
                            value: "On"
                        )

                        Divider()
                            .background(Color.white.opacity(0.1))
                            .padding(.leading, 60)

                        SettingsRow(
                            icon: "bell.badge.fill",
                            title: "Daily Reminders",
                            value: "10:00 AM"
                        )
                    }
                    .glassCard()
                    .padding(.horizontal)

                    // Categories breakdown
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Learning Progress")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal)

                        VStack(spacing: 12) {
                            ForEach(WordCategory.allCases, id: \.self) { category in
                                let count = stats.wordsByCategory[category] ?? 0
                                if count > 0 {
                                    CategoryProgressRow(
                                        category: category,
                                        count: count,
                                        total: stats.totalWords
                                    )
                                }
                            }
                        }
                    }
                    .glassCard()
                    .padding(.horizontal)

                    // About
                    VStack(spacing: 12) {
                        Text("CapIA v1.0")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))

                        Text("Powered by Apple Intelligence")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding(.bottom, 100)
                }
            }

            // Language picker sheet
            if showLanguagePicker {
                LanguagePickerSheet(
                    selectedLanguage: $appState.selectedLanguage,
                    isPresented: $showLanguagePicker
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private func calculateStats() -> LearningStats {
        let words = appState.learnedWords
        let totalWords = words.count
        let masteredWords = words.filter { $0.masteryLevel == .mastered }.count

        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let wordsThisWeek = words.filter { $0.dateCreated >= weekAgo }.count

        var wordsByCategory: [WordCategory: Int] = [:]
        for word in words {
            wordsByCategory[word.category, default: 0] += 1
        }

        return LearningStats(
            totalWords: totalWords,
            masteredWords: masteredWords,
            wordsThisWeek: wordsThisWeek,
            streakDays: 3, // TODO: Calculate actual streak
            wordsByCategory: wordsByCategory
        )
    }
}

// MARK: - Supporting Types
struct LearningStats {
    let totalWords: Int
    let masteredWords: Int
    let wordsThisWeek: Int
    let streakDays: Int
    let wordsByCategory: [WordCategory: Int]
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(color)

            Text(value)
                .font(.title.bold())
                .foregroundColor(.white)

            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(LiquidGlassStyle.glassBorder, lineWidth: 1)
                }
        }
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let title: String
    var value: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        Button {
            action?()
        } label: {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.cyan)
                    .frame(width: 30)

                Text(title)
                    .font(.body)
                    .foregroundColor(.white)

                Spacer()

                if let value = value {
                    Text(value)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.6))
                }

                if action != nil {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.4))
                }
            }
            .padding()
        }
        .disabled(action == nil)
    }
}

// MARK: - Category Progress Row
struct CategoryProgressRow: View {
    let category: WordCategory
    let count: Int
    let total: Int

    private var percentage: Double {
        guard total > 0 else { return 0 }
        return Double(count) / Double(total)
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: category.icon)
                        .foregroundColor(category.color)
                        .font(.caption)

                    Text(category.rawValue)
                        .font(.subheadline)
                        .foregroundColor(.white)
                }

                Spacer()

                Text("\(count)")
                    .font(.subheadline.bold())
                    .foregroundColor(.white.opacity(0.8))
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .frame(height: 6)

                    Capsule()
                        .fill(category.color)
                        .frame(width: geometry.size.width * percentage, height: 6)
                }
            }
            .frame(height: 6)
        }
        .padding()
    }
}

// MARK: - Language Picker Sheet
struct LanguagePickerSheet: View {
    @Binding var selectedLanguage: Language
    @Binding var isPresented: Bool

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        isPresented = false
                    }
                }

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 20) {
                    // Header
                    HStack {
                        Text("Choose Language")
                            .font(.title2.bold())
                            .foregroundColor(.white)

                        Spacer()

                        Button {
                            withAnimation {
                                isPresented = false
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    .padding()

                    // Language list
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(Language.allCases) { language in
                                Button {
                                    selectedLanguage = language
                                    withAnimation(.spring(response: 0.3)) {
                                        isPresented = false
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
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject({
            let state = AppState()
            state.learnedWords = [
                LearnedWord(
                    englishWord: "Coffee",
                    translatedWord: "Café",
                    language: "es",
                    category: .drinks
                )
            ]
            return state
        }())
}
