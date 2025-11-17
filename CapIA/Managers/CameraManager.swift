//
//  CameraManager.swift
//  CapIA
//
//  Camera session management with AVFoundation
//

import AVFoundation
import SwiftUI
import Combine

@MainActor
class CameraManager: NSObject, ObservableObject {
    @Published var isAuthorized = false
    @Published var isCameraReady = false
    @Published var capturedImage: UIImage?
    @Published var error: CameraError?

    private let session = AVCaptureSession()
    private var videoOutput = AVCapturePhotoOutput()
    private var currentDevice: AVCaptureDevice?

    private var sessionQueue = DispatchQueue(label: "com.capia.camera")

    enum CameraError: LocalizedError {
        case unauthorized
        case configurationFailed
        case captureF

ailed

        var errorDescription: String? {
            switch self {
            case .unauthorized:
                return "Camera access is required to identify objects"
            case .configurationFailed:
                return "Failed to configure camera"
            case .captureFailed:
                return "Failed to capture photo"
            }
        }
    }

    override init() {
        super.init()
        checkAuthorization()
    }

    func checkAuthorization() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isAuthorized = true
            setupCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor in
                    self?.isAuthorized = granted
                    if granted {
                        self?.setupCamera()
                    }
                }
            }
        default:
            isAuthorized = false
            error = .unauthorized
        }
    }

    private func setupCamera() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }

            self.session.beginConfiguration()

            // Configure session preset
            self.session.sessionPreset = .photo

            // Setup camera input
            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                Task { @MainActor in
                    self.error = .configurationFailed
                }
                return
            }

            do {
                let input = try AVCaptureDeviceInput(device: camera)
                if self.session.canAddInput(input) {
                    self.session.addInput(input)
                    self.currentDevice = camera
                }

                if self.session.canAddOutput(self.videoOutput) {
                    self.session.addOutput(self.videoOutput)
                    self.videoOutput.isHighResolutionCaptureEnabled = true
                }

                self.session.commitConfiguration()

                Task { @MainActor in
                    self.isCameraReady = true
                }
            } catch {
                Task { @MainActor in
                    self.error = .configurationFailed
                }
            }
        }
    }

    func startSession() {
        sessionQueue.async { [weak self] in
            self?.session.startRunning()
        }
    }

    func stopSession() {
        sessionQueue.async { [weak self] in
            self?.session.stopRunning()
        }
    }

    func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        settings.photoQualityPrioritization = .quality

        if let photoOutputConnection = videoOutput.connection(with: .video) {
            photoOutputConnection.videoOrientation = .portrait
        }

        videoOutput.capturePhoto(with: settings, delegate: self)
    }

    func getPreviewLayer() -> AVCaptureVideoPreviewLayer {
        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        return preview
    }
}

// MARK: - Photo Capture Delegate
extension CameraManager: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        if let error = error {
            Task { @MainActor in
                self.error = .captureFailed
            }
            return
        }

        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            Task { @MainActor in
                self.error = .captureFailed
            }
            return
        }

        Task { @MainActor in
            self.capturedImage = image
        }
    }
}
