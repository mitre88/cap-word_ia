//
//  LearnedWord.swift
//  CapIA
//
//  Model for learned words with sticker data
//

import Foundation
import SwiftUI

struct LearnedWord: Identifiable, Codable, Hashable {
    let id: UUID
    let englishWord: String
    let translatedWord: String
    let language: String
    let category: WordCategory
    let imageData: Data?
    let dateCreated: Date
    var reviewCount: Int
    var masteryLevel: MasteryLevel
    var lastReviewed: Date?

    init(
        id: UUID = UUID(),
        englishWord: String,
        translatedWord: String,
        language: String,
        category: WordCategory,
        imageData: Data? = nil,
        dateCreated: Date = Date(),
        reviewCount: Int = 0,
        masteryLevel: MasteryLevel = .new,
        lastReviewed: Date? = nil
    ) {
        self.id = id
        self.englishWord = englishWord
        self.translatedWord = translatedWord
        self.language = language
        self.category = category
        self.imageData = imageData
        self.dateCreated = dateCreated
        self.reviewCount = reviewCount
        self.masteryLevel = masteryLevel
        self.lastReviewed = lastReviewed
    }
}

enum WordCategory: String, Codable, CaseIterable {
    case food = "Food"
    case drinks = "Drinks"
    case animals = "Animals"
    case objects = "Objects"
    case nature = "Nature"
    case transportation = "Transportation"
    case clothing = "Clothing"
    case furniture = "Furniture"
    case technology = "Technology"
    case other = "Other"

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .drinks: return "cup.and.saucer.fill"
        case .animals: return "pawprint.fill"
        case .objects: return "cube.fill"
        case .nature: return "leaf.fill"
        case .transportation: return "car.fill"
        case .clothing: return "tshirt.fill"
        case .furniture: return "sofa.fill"
        case .technology: return "laptopcomputer"
        case .other: return "questionmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .food: return .orange
        case .drinks: return .blue
        case .animals: return .green
        case .objects: return .purple
        case .nature: return .mint
        case .transportation: return .red
        case .clothing: return .pink
        case .furniture: return .brown
        case .technology: return .cyan
        case .other: return .gray
        }
    }
}

enum MasteryLevel: String, Codable {
    case new = "New"
    case learning = "Learning"
    case familiar = "Familiar"
    case mastered = "Mastered"

    var color: Color {
        switch self {
        case .new: return .blue
        case .learning: return .yellow
        case .familiar: return .orange
        case .mastered: return .green
        }
    }

    var progress: Double {
        switch self {
        case .new: return 0.25
        case .learning: return 0.5
        case .familiar: return 0.75
        case .mastered: return 1.0
        }
    }
}
