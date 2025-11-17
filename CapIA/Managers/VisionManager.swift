//
//  VisionManager.swift
//  CapIA
//
//  Apple Intelligence Vision framework for object recognition
//

import Vision
import CoreML
import UIKit
import SwiftUI

@MainActor
class VisionManager: ObservableObject {
    @Published var recognizedObjects: [RecognizedObject] = []
    @Published var isProcessing = false
    @Published var error: VisionError?

    enum VisionError: LocalizedError {
        case processingFailed
        case noObjectsFound

        var errorDescription: String? {
            switch self {
            case .processingFailed:
                return "Failed to analyze image"
            case .noObjectsFound:
                return "No objects detected in the image"
            }
        }
    }

    struct RecognizedObject: Identifiable {
        let id = UUID()
        let identifier: String
        let confidence: Float
        let boundingBox: CGRect
    }

    func analyzeImage(_ image: UIImage) async {
        isProcessing = true
        defer { isProcessing = false }

        guard let cgImage = image.cgImage else {
            error = .processingFailed
            return
        }

        let request = VNRecognizeObjectsRequest { [weak self] request, error in
            Task { @MainActor in
                self?.handleObjectRecognition(request: request, error: error)
            }
        }

        // Alternative: Use VNCoreMLRequest with custom trained model
        let classificationRequest = VNClassifyImageRequest { [weak self] request, error in
            Task { @MainActor in
                self?.handleClassification(request: request, error: error)
            }
        }

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        do {
            try handler.perform([classificationRequest])
        } catch {
            self.error = .processingFailed
        }
    }

    private func handleClassification(request: VNRequest, error: Error?) {
        guard let observations = request.results as? [VNClassificationObservation] else {
            self.error = .processingFailed
            return
        }

        let significantObservations = observations.filter { $0.confidence > 0.3 }

        if significantObservations.isEmpty {
            self.error = .noObjectsFound
            return
        }

        recognizedObjects = significantObservations.prefix(5).map { observation in
            RecognizedObject(
                identifier: cleanIdentifier(observation.identifier),
                confidence: observation.confidence,
                boundingBox: .zero
            )
        }
    }

    private func handleObjectRecognition(request: VNRequest, error: Error?) {
        guard let observations = request.results as? [VNRecognizedObjectObservation] else {
            self.error = .processingFailed
            return
        }

        recognizedObjects = observations.prefix(5).map { observation in
            let topLabel = observation.labels.first
            return RecognizedObject(
                identifier: cleanIdentifier(topLabel?.identifier ?? "unknown"),
                confidence: topLabel?.confidence ?? 0,
                boundingBox: observation.boundingBox
            )
        }

        if recognizedObjects.isEmpty {
            self.error = .noObjectsFound
        }
    }

    private func cleanIdentifier(_ identifier: String) -> String {
        // Remove technical suffixes and clean up identifier
        let cleaned = identifier
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .components(separatedBy: ",")
            .first ?? identifier

        return cleaned.capitalized
    }

    func categorizeObject(_ objectName: String) -> WordCategory {
        let lowercased = objectName.lowercased()

        // Food keywords
        let foodKeywords = ["food", "fruit", "vegetable", "bread", "meat", "snack", "meal", "dessert", "cake", "pizza"]
        if foodKeywords.contains(where: { lowercased.contains($0) }) {
            return .food
        }

        // Drink keywords
        let drinkKeywords = ["coffee", "tea", "water", "juice", "drink", "beverage", "cup", "mug", "bottle"]
        if drinkKeywords.contains(where: { lowercased.contains($0) }) {
            return .drinks
        }

        // Animal keywords
        let animalKeywords = ["dog", "cat", "bird", "animal", "pet", "fish", "horse", "cow"]
        if animalKeywords.contains(where: { lowercased.contains($0) }) {
            return .animals
        }

        // Nature keywords
        let natureKeywords = ["tree", "flower", "plant", "leaf", "grass", "nature", "garden"]
        if natureKeywords.contains(where: { lowercased.contains($0) }) {
            return .nature
        }

        // Transportation keywords
        let transportKeywords = ["car", "vehicle", "bike", "bicycle", "bus", "train", "plane", "truck"]
        if transportKeywords.contains(where: { lowercased.contains($0) }) {
            return .transportation
        }

        // Clothing keywords
        let clothingKeywords = ["shirt", "pants", "dress", "shoes", "hat", "jacket", "clothing", "wear"]
        if clothingKeywords.contains(where: { lowercased.contains($0) }) {
            return .clothing
        }

        // Furniture keywords
        let furnitureKeywords = ["chair", "table", "desk", "sofa", "bed", "furniture", "couch"]
        if furnitureKeywords.contains(where: { lowercased.contains($0) }) {
            return .furniture
        }

        // Technology keywords
        let techKeywords = ["phone", "computer", "laptop", "screen", "keyboard", "mouse", "technology", "device"]
        if techKeywords.contains(where: { lowercased.contains($0) }) {
            return .technology
        }

        return .other
    }
}
