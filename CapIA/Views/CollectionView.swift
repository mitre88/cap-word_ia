//
//  CollectionView.swift
//  CapIA
//
//  Display all learned words as interactive stickers
//

import SwiftUI

struct CollectionView: View {
    @EnvironmentObject var appState: AppState
    @State private var searchText = ""
    @State private var selectedCategory: WordCategory?
    @State private var selectedWord: LearnedWord?

    private var filteredWords: [LearnedWord] {
        var words = appState.learnedWords

        if let category = selectedCategory {
            words = words.filter { $0.category == category }
        }

        if !searchText.isEmpty {
            words = words.filter {
                $0.englishWord.localizedCaseInsensitiveContains(searchText) ||
                $0.translatedWord.localizedCaseInsensitiveContains(searchText)
            }
        }

        return words
    }

    var body: some View {
        ZStack {
            AnimatedGradientBackground()

            VStack(spacing: 0) {
                // Header
                VStack(spacing: 20) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("My Collection")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .foregroundColor(.white)

                            Text("\(appState.learnedWords.count) words learned")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                        }

                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.top, 60)

                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.white.opacity(0.6))

                        TextField("Search words...", text: $searchText)
                            .foregroundColor(.white)
                            .tint(.cyan)
                    }
                    .padding()
                    .background {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .overlay {
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(LiquidGlassStyle.glassBorder, lineWidth: 1)
                            }
                    }
                    .padding(.horizontal)

                    // Category filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            CategoryChip(
                                title: "All",
                                icon: "square.grid.2x2.fill",
                                isSelected: selectedCategory == nil
                            ) {
                                withAnimation {
                                    selectedCategory = nil
                                }
                            }

                            ForEach(WordCategory.allCases, id: \.self) { category in
                                CategoryChip(
                                    title: category.rawValue,
                                    icon: category.icon,
                                    color: category.color,
                                    isSelected: selectedCategory == category
                                ) {
                                    withAnimation {
                                        selectedCategory = category
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                // Words grid
                if filteredWords.isEmpty {
                    EmptyStateView()
                } else {
                    ScrollView {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ],
                            spacing: 16
                        ) {
                            ForEach(filteredWords) { word in
                                WordStickerCard(word: word)
                                    .onTapGesture {
                                        selectedWord = word
                                    }
                            }
                        }
                        .padding()
                    }
                }

                Spacer()
            }

            // Word detail view
            if let word = selectedWord {
                WordDetailView(word: word) {
                    withAnimation {
                        selectedWord = nil
                    }
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
    }
}

// MARK: - Word Sticker Card
struct WordStickerCard: View {
    let word: LearnedWord
    @State private var isPressed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Category badge
            HStack {
                Image(systemName: word.category.icon)
                    .font(.caption)
                    .foregroundColor(word.category.color)

                Text(word.category.rawValue)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))

                Spacer()
            }

            Spacer()

            // Words
            VStack(alignment: .leading, spacing: 6) {
                Text(word.translatedWord)
                    .font(.title2.bold())
                    .foregroundColor(.white)
                    .lineLimit(1)

                Text(word.englishWord)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(1)
            }

            // Progress indicator
            HStack(spacing: 6) {
                Circle()
                    .fill(word.masteryLevel.color)
                    .frame(width: 8, height: 8)

                Text(word.masteryLevel.rawValue)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding()
        .frame(height: 180)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(LiquidGlassStyle.glassBorder, lineWidth: 1)
                }
                .shadow(color: word.category.color.opacity(0.3), radius: 15, x: 0, y: 8)
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .onLongPressGesture(minimumDuration: 0.1) {
            // Play sound
            AudioServicesPlaySystemSound(1104)
        } onPressingChanged: { pressing in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = pressing
            }
        }
    }
}

// MARK: - Category Chip
struct CategoryChip: View {
    let title: String
    let icon: String
    var color: Color = .blue
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.caption)

                Text(title)
                    .font(.subheadline.weight(.medium))
            }
            .foregroundColor(isSelected ? .white : .white.opacity(0.7))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background {
                if isSelected {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                } else {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Capsule()
                                .stroke(LiquidGlassStyle.glassBorder, lineWidth: 1)
                        }
                }
            }
        }
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 70))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.cyan, .blue],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: 8) {
                Text("No Words Yet")
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Text("Start capturing objects to build your collection")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            Spacer()
        }
    }
}

// MARK: - Word Detail View
struct WordDetailView: View {
    let word: LearnedWord
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }

            VStack(spacing: 30) {
                // Close button
                HStack {
                    Spacer()
                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.6))
                    }
                }

                // Main content
                VStack(spacing: 20) {
                    // Category badge
                    HStack(spacing: 8) {
                        Image(systemName: word.category.icon)
                            .foregroundColor(word.category.color)
                        Text(word.category.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background {
                        Capsule()
                            .fill(.ultraThinMaterial)
                    }

                    // Words
                    VStack(spacing: 12) {
                        Text(word.translatedWord)
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text(word.englishWord)
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.8))
                    }

                    // Stats
                    HStack(spacing: 30) {
                        StatItem(title: "Reviews", value: "\(word.reviewCount)")
                        StatItem(title: "Mastery", value: word.masteryLevel.rawValue)
                        StatItem(title: "Days", value: "\(daysSinceCreation(word.dateCreated))")
                    }
                }

                // Action buttons
                HStack(spacing: 16) {
                    Button {
                        // Play pronunciation
                        AudioServicesPlaySystemSound(1104)
                    } label: {
                        Image(systemName: "speaker.wave.3.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .glassButtonStyle()

                    Button {
                        // Practice this word
                    } label: {
                        HStack {
                            Image(systemName: "brain.head.profile")
                            Text("Practice")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                    }
                    .glassButtonStyle(isProminent: true)
                }
            }
            .padding(30)
            .background {
                RoundedRectangle(cornerRadius: 30)
                    .fill(.ultraThickMaterial)
            }
            .padding(30)
        }
    }

    private func daysSinceCreation(_ date: Date) -> Int {
        Calendar.current.dateComponents([.day], from: date, to: Date()).day ?? 0
    }
}

struct StatItem: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.title3.bold())
                .foregroundColor(.white)

            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
        }
    }
}

#Preview {
    CollectionView()
        .environmentObject({
            let state = AppState()
            state.learnedWords = [
                LearnedWord(
                    englishWord: "Coffee",
                    translatedWord: "Café",
                    language: "es",
                    category: .drinks
                ),
                LearnedWord(
                    englishWord: "Table",
                    translatedWord: "Mesa",
                    language: "es",
                    category: .furniture
                )
            ]
            return state
        }())
}
