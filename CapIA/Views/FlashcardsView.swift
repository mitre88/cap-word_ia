//
//  FlashcardsView.swift
//  CapIA
//
//  Interactive flashcard practice with smooth animations
//

import SwiftUI

struct FlashcardsView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentIndex = 0
    @State private var showingAnswer = false
    @State private var dragOffset: CGSize = .zero
    @State private var rotation: Double = 0
    @State private var isFlipping = false

    private var currentWord: LearnedWord? {
        guard !appState.learnedWords.isEmpty,
              currentIndex < appState.learnedWords.count else {
            return nil
        }
        return appState.learnedWords[currentIndex]
    }

    var body: some View {
        ZStack {
            AnimatedGradientBackground()

            if appState.learnedWords.isEmpty {
                EmptyFlashcardsView()
            } else {
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 20) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Practice")
                                    .font(.system(size: 34, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)

                                Text("\(currentIndex + 1) of \(appState.learnedWords.count)")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.7))
                            }

                            Spacer()

                            Button {
                                shuffleCards()
                            } label: {
                                Image(systemName: "shuffle")
                                    .font(.title3)
                                    .foregroundColor(.white)
                                    .padding(12)
                                    .background {
                                        Circle()
                                            .fill(.ultraThinMaterial)
                                    }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 60)

                        // Progress bar
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(.ultraThinMaterial)
                                    .frame(height: 6)

                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [.cyan, .blue],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(
                                        width: geometry.size.width * CGFloat(currentIndex + 1) / CGFloat(max(appState.learnedWords.count, 1)),
                                        height: 6
                                    )
                            }
                        }
                        .frame(height: 6)
                        .padding(.horizontal)
                    }

                    Spacer()

                    // Flashcard
                    if let word = currentWord {
                        FlashcardView(
                            word: word,
                            showingAnswer: showingAnswer,
                            dragOffset: dragOffset,
                            rotation: rotation
                        )
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    dragOffset = value.translation
                                    rotation = Double(value.translation.width / 20)
                                }
                                .onEnded { value in
                                    handleSwipe(value.translation)
                                }
                        )
                        .onTapGesture {
                            flipCard()
                        }
                    }

                    Spacer()

                    // Controls
                    VStack(spacing: 20) {
                        // Flip instruction
                        if !showingAnswer {
                            HStack(spacing: 8) {
                                Image(systemName: "hand.tap.fill")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))

                                Text("Tap to reveal")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            .transition(.opacity)
                        }

                        // Action buttons
                        HStack(spacing: 20) {
                            // Don't know button
                            Button {
                                markAsIncorrect()
                            } label: {
                                VStack(spacing: 8) {
                                    Image(systemName: "xmark")
                                        .font(.title2)
                                        .foregroundColor(.red)

                                    Text("Don't Know")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                .frame(width: 100, height: 100)
                            }
                            .glassButtonStyle()

                            // Flip button
                            Button {
                                flipCard()
                            } label: {
                                VStack(spacing: 8) {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(.title2)
                                        .foregroundColor(.white)

                                    Text("Flip")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                .frame(width: 100, height: 100)
                            }
                            .glassButtonStyle()

                            // Know it button
                            Button {
                                markAsCorrect()
                            } label: {
                                VStack(spacing: 8) {
                                    Image(systemName: "checkmark")
                                        .font(.title2)
                                        .foregroundColor(.green)

                                    Text("Know It")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                .frame(width: 100, height: 100)
                            }
                            .glassButtonStyle()
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }
    }

    private func flipCard() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            showingAnswer.toggle()
        }

        // Play sound
        AudioServicesPlaySystemSound(1104)
    }

    private func handleSwipe(_ translation: CGSize) {
        if abs(translation.width) > 100 {
            if translation.width > 0 {
                markAsCorrect()
            } else {
                markAsIncorrect()
            }
        } else {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                dragOffset = .zero
                rotation = 0
            }
        }
    }

    private func markAsCorrect() {
        updateMastery(correct: true)
        nextCard()
    }

    private func markAsIncorrect() {
        updateMastery(correct: false)
        nextCard()
    }

    private func updateMastery(correct: Bool) {
        guard var word = currentWord,
              let index = appState.learnedWords.firstIndex(where: { $0.id == word.id }) else {
            return
        }

        word.reviewCount += 1
        word.lastReviewed = Date()

        if correct {
            switch word.masteryLevel {
            case .new:
                word.masteryLevel = .learning
            case .learning:
                word.masteryLevel = .familiar
            case .familiar:
                word.masteryLevel = .mastered
            case .mastered:
                break
            }
        }

        appState.learnedWords[index] = word
    }

    private func nextCard() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            dragOffset = CGSize(width: 500, height: 0)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation {
                currentIndex = (currentIndex + 1) % appState.learnedWords.count
                showingAnswer = false
                dragOffset = .zero
                rotation = 0
            }
        }

        AudioServicesPlaySystemSound(1103)
    }

    private func shuffleCards() {
        withAnimation {
            appState.learnedWords.shuffle()
            currentIndex = 0
            showingAnswer = false
        }
    }
}

// MARK: - Flashcard View
struct FlashcardView: View {
    let word: LearnedWord
    let showingAnswer: Bool
    let dragOffset: CGSize
    let rotation: Double

    var body: some View {
        ZStack {
            // Back (Answer)
            CardFace(
                text: word.englishWord,
                subtitle: word.category.rawValue,
                gradient: [word.category.color, word.category.color.opacity(0.7)],
                icon: word.category.icon
            )
            .opacity(showingAnswer ? 1 : 0)
            .rotation3DEffect(
                .degrees(showingAnswer ? 0 : 180),
                axis: (x: 0, y: 1, z: 0)
            )

            // Front (Question)
            CardFace(
                text: word.translatedWord,
                subtitle: "What is this in English?",
                gradient: [.cyan, .blue],
                icon: "questionmark.circle.fill"
            )
            .opacity(showingAnswer ? 0 : 1)
            .rotation3DEffect(
                .degrees(showingAnswer ? 180 : 0),
                axis: (x: 0, y: 1, z: 0)
            )
        }
        .frame(width: 320, height: 440)
        .rotation3DEffect(
            .degrees(rotation),
            axis: (x: 0, y: 1, z: 0)
        )
        .offset(dragOffset)
    }
}

// MARK: - Card Face
struct CardFace: View {
    let text: String
    let subtitle: String
    let gradient: [Color]
    let icon: String

    var body: some View {
        VStack(spacing: 30) {
            Spacer()

            // Icon
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.8)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Main text
            Text(text)
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.5)
                .lineLimit(3)

            // Subtitle
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
                .textCase(.uppercase)
                .tracking(1)

            Spacer()
        }
        .padding(30)
        .frame(width: 320, height: 440)
        .background {
            RoundedRectangle(cornerRadius: 30)
                .fill(
                    LinearGradient(
                        colors: gradient.map { $0.opacity(0.3) },
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 30)
                        .fill(.ultraThinMaterial)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 30)
                        .stroke(
                            LinearGradient(
                                colors: gradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                }
                .shadow(color: gradient.first?.opacity(0.5) ?? .clear, radius: 30, x: 0, y: 20)
        }
    }
}

// MARK: - Empty State
struct EmptyFlashcardsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "rectangle.stack.badge.play")
                .font(.system(size: 70))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.cyan, .blue],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: 8) {
                Text("No Flashcards Yet")
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Text("Capture some objects first to start practicing")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
        }
    }
}

#Preview {
    FlashcardsView()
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
