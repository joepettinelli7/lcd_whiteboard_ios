//
//  Camera.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/23/25.
//
import AVFoundation
import CoreImage
import UIKit
import os.log


fileprivate let logger = Logger(subsystem: "com.lcd-whiteboard-org.lcd-whiteboard-ios", category: "Camera")


final class Camera: NSObject {
    
    private let session = AVCaptureSession()
    private var isSessionConfigured = false
    private var deviceInput: AVCaptureDeviceInput?
    private var photoOutput: AVCapturePhotoOutput?
    private var videoOutput: AVCaptureVideoDataOutput?
    private var sessionQueue: DispatchQueue!
    @Published var detectedQRCode: String?
    
    override init() {
        super.init()
        // Create queue for camera
        sessionQueue = DispatchQueue(label: "session queue")
    }
    
    private var allCaptureDevices: [AVCaptureDevice] {
        AVCaptureDevice.DiscoverySession(deviceTypes:
                                            [.builtInTrueDepthCamera, .builtInDualCamera],
                                         mediaType: .video, position: .unspecified).devices
    }
    
    private var backCaptureDevices: [AVCaptureDevice] {
        allCaptureDevices
            .filter { $0.position == .back }
    }

    private var captureDevices: [AVCaptureDevice] {
        // Initialize empty array of devices
        var devices = [AVCaptureDevice]()
        if let backDevice = backCaptureDevices.first {
            devices += [backDevice]
        }
        return devices
    }

    private var availableCaptureDevices: [AVCaptureDevice] {
        // Available if connected and not suspended
        captureDevices
            .filter( {$0.isConnected} )
            .filter( {!$0.isSuspended} )
    }
    
    private var captureDevice: AVCaptureDevice? {
        // Update session if valid capture device is set
        didSet {
            guard let captureDevice = captureDevice else {return}
            logger.debug("Using capture device: \(captureDevice.localizedName)")
        }
    }
    
    private var addToPreviewStream: ((CIImage) -> Void)?
    
    var isPreviewPaused = false
    
    lazy var previewStream: AsyncStream<CIImage> = {
        // Only create stream first time previewStream is accessed
        // This image stream is handled by the camera data model
        AsyncStream { continuation in
            addToPreviewStream = {ciImage in
                if !self.isPreviewPaused {
                    continuation.yield(ciImage)
                }
            }
        }
    }()
    
    private func configureSession(completionHandler: (_ success: Bool) -> Void) {
        // Configure the session
        var success = false
        self.session.beginConfiguration()

        defer {
            self.session.commitConfiguration()
            completionHandler(success)
        }

        guard
            let captureDevice = captureDevice,
            let deviceInput = try? AVCaptureDeviceInput(device: captureDevice)
        else {
            logger.error("Failed to obtain video input.")
            return
        }

        let photoOutput = AVCapturePhotoOutput()

        session.sessionPreset = AVCaptureSession.Preset.photo

        let videoOutput = AVCaptureVideoDataOutput()
        let metadataOutput = AVCaptureMetadataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "VideoDataOutputQueue"))
        guard session.canAddInput(deviceInput) else {
            logger.error("Unable to add device input to capture session.")
            return
        }
        guard session.canAddOutput(photoOutput) else {
            logger.error("Unable to add photo output to capture session.")
            return
        }
        guard session.canAddOutput(videoOutput) else {
            logger.error("Unable to add video output to capture session.")
            return
        }
        guard session.canAddOutput(metadataOutput) else {
            logger.error("Unable to add metadata output to capture session.")
            return
        }
        
        session.addInput(deviceInput)
        session.addOutput(photoOutput)
        session.addOutput(videoOutput)
        session.addOutput(metadataOutput)
        
        metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
        metadataOutput.metadataObjectTypes = [.qr]
        
        self.deviceInput = deviceInput
        self.photoOutput = photoOutput
        self.videoOutput = videoOutput
        
        photoOutput.maxPhotoQualityPrioritization = .balanced
        
        isSessionConfigured = true
        success = true
    }
    
    private func checkAuthorization() async -> Bool {
        // Check whether user allows app to have camera access
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            logger.debug("Camera access authorized.")
            return true
        case .notDetermined:
            logger.debug("Camera access not determined.")
            sessionQueue.suspend()
            let status = await AVCaptureDevice.requestAccess(for: .video)
            sessionQueue.resume()
            return status
        case .denied:
            logger.debug("Camera library access denied.")
            return false
        case .restricted:
            logger.debug("Camera library access restricted.")
            return false
        @unknown default:
            return false
        }
    }
    
    private func deviceInputFor(device: AVCaptureDevice?) -> AVCaptureDeviceInput? {
        // Get device input for the device
        guard let validDevice = device else {return nil}
        do {
            return try AVCaptureDeviceInput(device: validDevice)
        } catch let error {
            logger.error("Error getting capture device input: \(error.localizedDescription)")
            return nil
        }
    }
    
    func start() async {
        // Start the camera
        let authorized = await checkAuthorization()
        guard authorized else {
            logger.error("Camera access was not authorized.")
            return
        }
        if isSessionConfigured {
            if !session.isRunning {
                sessionQueue.async { [self] in
                    self.session.startRunning()
                }
            }
            logger.info("Started camera")
            return
        }
        
        sessionQueue.async { [self] in
            if captureDevice == nil {
                captureDevice = availableCaptureDevices.first ?? AVCaptureDevice.default(for: .video)
            }
            
            self.configureSession { success in
                guard success else { return }
                logger.info("Started camera")
                self.session.startRunning()
            }
        }
    }
    
    func stop() {
        // Stop the camera
        guard isSessionConfigured else {return}
        if session.isRunning {
            sessionQueue.async {
                self.session.stopRunning()
                logger.info("Stopped camera")
            }
        }
    }
}


extension Camera: AVCaptureMetadataOutputObjectsDelegate {
    // Extend camera because need metadata to detect QR code
    
    func metadataOutput(_ output: AVCaptureMetadataOutput,
                        didOutput metadataObjects: [AVMetadataObject],
                        from connection: AVCaptureConnection) {
        // print(metadataObjects)
        if let metadataObject = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
           metadataObject.type == .qr,
           let stringValue = metadataObject.stringValue {
            DispatchQueue.main.async {
                self.detectedQRCode = stringValue
            }
        }
    }
}


extension Camera: AVCaptureVideoDataOutputSampleBufferDelegate {
    // Extend camera because need delegate for image stream
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = sampleBuffer.imageBuffer else { return }
        addToPreviewStream?(CIImage(cvPixelBuffer: pixelBuffer))
    }
}
