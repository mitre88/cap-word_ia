//
//  CapIAApp.swift
//  CapIA - Language Learning with Apple Intelligence
//
//  Created with Swift 6.0 for iOS 18+
//

import SwiftUI

@main
struct CapIAApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var themeManager = ThemeManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(themeManager)
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - App State Manager
@MainActor
class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool = false
    @Published var selectedLanguage: Language = .spanish
    @Published var learnedWords: [LearnedWord] = [] {
        didSet {
            saveWords()
        }
    }

    private let persistence = PersistenceManager.shared

    init() {
        loadUserPreferences()
        loadWords()
    }

    func loadUserPreferences() {
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        if let languageCode = UserDefaults.standard.string(forKey: "selectedLanguage"),
           let language = Language(rawValue: languageCode) {
            selectedLanguage = language
        }
    }

    func loadWords() {
        learnedWords = persistence.loadFromUserDefaults()
    }

    func saveWords() {
        persistence.saveToUserDefaults(learnedWords)
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
    }

    func setLanguage(_ language: Language) {
        selectedLanguage = language
        UserDefaults.standard.set(language.rawValue, forKey: "selectedLanguage")
    }
}
