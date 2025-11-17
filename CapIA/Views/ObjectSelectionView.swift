//
//  ObjectSelectionView.swift
//  CapIA
//
//  Select and save recognized objects
//

import SwiftUI

struct ObjectSelectionView: View {
    let objects: [VisionManager.RecognizedObject]
    let visionManager: VisionManager
    let translationManager: TranslationManager
    let selectedLanguage: Language

    var onObjectSelected: (LearnedWord) -> Void
    var onDismiss: () -> Void

    @State private var selectedObject: VisionManager.RecognizedObject?
    @State private var translation: String = ""
    @State private var isLoadingTranslation = false
    @State private var showSticker = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 24) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Object Detected!")
                            .font(.title2.bold())
                            .foregroundColor(.white)

                        Text("Select what you see")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }

                    Spacer()

                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                .padding()

                // Object options
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(objects) { object in
                            ObjectCard(
                                object: object,
                                isSelected: selectedObject?.id == object.id,
                                translation: selectedObject?.id == object.id ? translation : nil,
                                isLoadingTranslation: isLoadingTranslation
                            )
                            .onTapGesture {
                                selectObject(object)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .frame(maxHeight: 400)

                // Save button
                if selectedObject != nil && !translation.isEmpty {
                    Button {
                        saveWord()
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)

                            Text("Add to Collection")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                    }
                    .glassButtonStyle(isProminent: true)
                    .padding(.horizontal)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.vertical, 20)
            .background {
                RoundedRectangle(cornerRadius: 30)
                    .fill(.ultraThickMaterial)
            }
            .padding()
        }
    }

    private func selectObject(_ object: VisionManager.RecognizedObject) {
        selectedObject = object
        isLoadingTranslation = true

        Task {
            if let translatedWord = await translationManager.translate(
                text: object.identifier,
                to: selectedLanguage
            ) {
                await MainActor.run {
                    translation = translatedWord
                    isLoadingTranslation = false
                    showSticker = true
                }
            }
        }
    }

    private func saveWord() {
        guard let object = selectedObject else { return }

        let category = visionManager.categorizeObject(object.identifier)
        let learnedWord = LearnedWord(
            englishWord: object.identifier,
            translatedWord: translation,
            language: selectedLanguage.rawValue,
            category: category,
            imageData: nil
        )

        // Play success sound
        AudioServicesPlaySystemSound(1103)

        onObjectSelected(learnedWord)
    }
}

// MARK: - Object Card
struct ObjectCard: View {
    let object: VisionManager.RecognizedObject
    let isSelected: Bool
    let translation: String?
    let isLoadingTranslation: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(object.identifier)
                        .font(.title3.bold())
                        .foregroundColor(.white)

                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.green)
                            .font(.caption)

                        Text("\(Int(object.confidence * 100))% confident")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title2)
                }
            }

            if isSelected {
                Divider()
                    .background(Color.white.opacity(0.2))

                if isLoadingTranslation {
                    HStack {
                        ProgressView()
                            .tint(.white)

                        Text("Translating...")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                } else if let translation = translation {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Translation")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                            .textCase(.uppercase)
                            .tracking(1)

                        Text(translation)
                            .font(.title2.bold())
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                }
            }
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(isSelected ?
                    .ultraThinMaterial.opacity(0.8) :
                    .ultraThinMaterial.opacity(0.5))
                .overlay {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                    }
                }
        }
    }
}

#Preview {
    ZStack {
        AnimatedGradientBackground()

        ObjectSelectionView(
            objects: [
                VisionManager.RecognizedObject(
                    identifier: "Coffee Cup",
                    confidence: 0.95,
                    boundingBox: .zero
                ),
                VisionManager.RecognizedObject(
                    identifier: "Mug",
                    confidence: 0.87,
                    boundingBox: .zero
                )
            ],
            visionManager: VisionManager(),
            translationManager: TranslationManager(),
            selectedLanguage: .spanish,
            onObjectSelected: { _ in },
            onDismiss: {}
        )
    }
}
