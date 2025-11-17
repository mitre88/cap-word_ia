//
//  CameraView.swift
//  CapIA
//
//  Beautiful camera interface with AR-like overlay
//

import SwiftUI
import AVFoundation

struct CameraView: View {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var visionManager = VisionManager()
    @StateObject private var translationManager = TranslationManager()
    @EnvironmentObject var appState: AppState

    @State private var showObjectSelection = false
    @State private var showSuccessAnimation = false
    @State private var captureAnimation = false
    @State private var processingAnimation = false

    var body: some View {
        ZStack {
            // Camera preview
            CameraPreview(cameraManager: cameraManager)
                .ignoresSafeArea()

            // Vignette overlay
            Rectangle()
                .fill(
                    RadialGradient(
                        colors: [.clear, .black.opacity(0.3)],
                        center: .center,
                        startRadius: 100,
                        endRadius: 400
                    )
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // UI Overlay
            VStack {
                // Top bar
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("CapIA")
                            .font(.title3.bold())
                            .foregroundColor(.white)

                        Text("Learning \(appState.selectedLanguage.displayName)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }

                    Spacer()

                    // Language selector
                    Button {
                        // Show language picker
                    } label: {
                        HStack(spacing: 6) {
                            Text(appState.selectedLanguage.flag)
                                .font(.title3)
                            Image(systemName: "chevron.down")
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background {
                            Capsule()
                                .fill(.ultraThinMaterial)
                        }
                    }
                }
                .padding()
                .padding(.top, 40)

                Spacer()

                // Center targeting reticle
                if !showObjectSelection && !processingAnimation {
                    ZStack {
                        // Outer ring
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 3
                            )
                            .frame(width: 200, height: 200)
                            .blur(radius: 1)

                        // Corner brackets
                        ForEach(0..<4) { index in
                            ReticleCorner()
                                .rotationEffect(.degrees(Double(index) * 90))
                        }

                        // Center dot
                        Circle()
                            .fill(.white)
                            .frame(width: 8, height: 8)

                        // Instruction text
                        VStack {
                            Spacer()
                                .frame(height: 240)

                            Text("Point at an object")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background {
                                    Capsule()
                                        .fill(.ultraThinMaterial)
                                }
                        }
                    }
                    .scaleEffect(captureAnimation ? 0.9 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: captureAnimation)
                }

                // Processing indicator
                if processingAnimation {
                    VStack(spacing: 20) {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(1.5)

                        Text("Analyzing with AI...")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background {
                                Capsule()
                                    .fill(.ultraThinMaterial)
                            }
                    }
                }

                Spacer()

                // Capture button
                if !showObjectSelection {
                    Button {
                        capturePhoto()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(.white.opacity(0.3))
                                .frame(width: 90, height: 90)

                            Circle()
                                .stroke(.white, lineWidth: 4)
                                .frame(width: 90, height: 90)

                            Circle()
                                .fill(.white)
                                .frame(width: 70, height: 70)
                        }
                    }
                    .scaleEffect(captureAnimation ? 0.8 : 1.0)
                    .padding(.bottom, 40)
                }
            }

            // Object selection sheet
            if showObjectSelection {
                ObjectSelectionView(
                    objects: visionManager.recognizedObjects,
                    visionManager: visionManager,
                    translationManager: translationManager,
                    selectedLanguage: appState.selectedLanguage,
                    onObjectSelected: { learnedWord in
                        appState.learnedWords.append(learnedWord)
                        showSuccessAnimation = true

                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            showObjectSelection = false
                            showSuccessAnimation = false
                        }
                    },
                    onDismiss: {
                        showObjectSelection = false
                    }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // Success animation
            if showSuccessAnimation {
                SuccessAnimationView()
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear {
            cameraManager.startSession()
        }
        .onDisappear {
            cameraManager.stopSession()
        }
    }

    private func capturePhoto() {
        captureAnimation = true
        AudioServicesPlaySystemSound(1108) // Camera shutter sound

        cameraManager.capturePhoto()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            captureAnimation = false
            processingAnimation = true

            // Process captured image
            if let image = cameraManager.capturedImage {
                Task {
                    await visionManager.analyzeImage(image)
                    processingAnimation = false

                    if !visionManager.recognizedObjects.isEmpty {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            showObjectSelection = true
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Camera Preview
struct CameraPreview: UIViewRepresentable {
    let cameraManager: CameraManager

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = .black

        let previewLayer = cameraManager.getPreviewLayer()
        previewLayer.frame = view.bounds
        view.layer.addSublayer(previewLayer)

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let layer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            DispatchQueue.main.async {
                layer.frame = uiView.bounds
            }
        }
    }
}

// MARK: - Reticle Corner
struct ReticleCorner: View {
    var body: some View {
        VStack {
            HStack {
                RoundedRectangle(cornerRadius: 2)
                    .fill(.white)
                    .frame(width: 30, height: 3)

                Spacer()
            }

            Spacer()
        }
        .frame(width: 100, height: 100)
    }
}

// MARK: - Success Animation
struct SuccessAnimationView: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.green.opacity(0.3), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 100
                    )
                )
                .frame(width: 200, height: 200)
                .scaleEffect(scale)
                .opacity(opacity)

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.green, .mint],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .scaleEffect(scale)
                .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }

            withAnimation(.easeOut(duration: 0.3).delay(1.0)) {
                opacity = 0
            }
        }
    }
}

#Preview {
    CameraView()
        .environmentObject(AppState())
}
