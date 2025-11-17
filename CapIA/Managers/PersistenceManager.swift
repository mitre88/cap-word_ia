//
//  PersistenceManager.swift
//  CapIA
//
//  CoreData persistence for learned words
//

import Foundation
import CoreData

@MainActor
class PersistenceManager: ObservableObject {
    static let shared = PersistenceManager()

    let container: NSPersistentContainer

    init() {
        container = NSPersistentContainer(name: "CapIA")

        container.loadPersistentStores { description, error in
            if let error = error {
                print("❌ Core Data failed to load: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func saveContext() {
        let context = container.viewContext

        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("❌ Failed to save context: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - CRUD Operations

    func saveWord(_ word: LearnedWord) {
        let context = container.viewContext
        let entity = LearnedWordEntity(context: context)

        entity.id = word.id
        entity.englishWord = word.englishWord
        entity.translatedWord = word.translatedWord
        entity.language = word.language
        entity.category = word.category.rawValue
        entity.imageData = word.imageData
        entity.dateCreated = word.dateCreated
        entity.reviewCount = Int16(word.reviewCount)
        entity.masteryLevel = word.masteryLevel.rawValue
        entity.lastReviewed = word.lastReviewed

        saveContext()
    }

    func fetchWords() -> [LearnedWord] {
        let context = container.viewContext
        let request: NSFetchRequest<LearnedWordEntity> = LearnedWordEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \LearnedWordEntity.dateCreated, ascending: false)]

        do {
            let entities = try context.fetch(request)
            return entities.compactMap { entity in
                guard let id = entity.id,
                      let english = entity.englishWord,
                      let translated = entity.translatedWord,
                      let language = entity.language,
                      let categoryRaw = entity.category,
                      let category = WordCategory(rawValue: categoryRaw),
                      let dateCreated = entity.dateCreated,
                      let masteryRaw = entity.masteryLevel,
                      let mastery = MasteryLevel(rawValue: masteryRaw) else {
                    return nil
                }

                return LearnedWord(
                    id: id,
                    englishWord: english,
                    translatedWord: translated,
                    language: language,
                    category: category,
                    imageData: entity.imageData,
                    dateCreated: dateCreated,
                    reviewCount: Int(entity.reviewCount),
                    masteryLevel: mastery,
                    lastReviewed: entity.lastReviewed
                )
            }
        } catch {
            print("❌ Failed to fetch words: \(error.localizedDescription)")
            return []
        }
    }

    func deleteWord(_ word: LearnedWord) {
        let context = container.viewContext
        let request: NSFetchRequest<LearnedWordEntity> = LearnedWordEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", word.id as CVarArg)

        do {
            let entities = try context.fetch(request)
            entities.forEach { context.delete($0) }
            saveContext()
        } catch {
            print("❌ Failed to delete word: \(error.localizedDescription)")
        }
    }

    func updateWord(_ word: LearnedWord) {
        let context = container.viewContext
        let request: NSFetchRequest<LearnedWordEntity> = LearnedWordEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", word.id as CVarArg)

        do {
            let entities = try context.fetch(request)
            if let entity = entities.first {
                entity.reviewCount = Int16(word.reviewCount)
                entity.masteryLevel = word.masteryLevel.rawValue
                entity.lastReviewed = word.lastReviewed
                saveContext()
            }
        } catch {
            print("❌ Failed to update word: \(error.localizedDescription)")
        }
    }
}

// MARK: - Core Data Model (Define in Xcode's Data Model Editor)
// For now, we'll use a simple approach with UserDefaults as fallback

extension PersistenceManager {
    func saveToUserDefaults(_ words: [LearnedWord]) {
        if let encoded = try? JSONEncoder().encode(words) {
            UserDefaults.standard.set(encoded, forKey: "learnedWords")
        }
    }

    func loadFromUserDefaults() -> [LearnedWord] {
        guard let data = UserDefaults.standard.data(forKey: "learnedWords"),
              let words = try? JSONDecoder().decode([LearnedWord].self, from: data) else {
            return []
        }
        return words
    }
}
