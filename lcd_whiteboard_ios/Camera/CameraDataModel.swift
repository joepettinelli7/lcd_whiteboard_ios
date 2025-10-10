//
//  CameraDataModel.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/23/25.
//
import AVFoundation
import SwiftUI
import Combine
import os.log


fileprivate let logger = Logger(subsystem: "com.lcd-whiteboard-org.lcd-whiteboard-ios", category: "Camera")


final class CameraDataModel: ObservableObject {
    
    let camera = Camera()
    @Published var viewfinderImage: Image?
    @Published var scannedCode: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        Task {
            await handleCameraPreviews()
        }
        
        camera.$detectedQRCode
            .receive(on: DispatchQueue.main)
            .assign(to: \.scannedCode, on: self)
            .store(in: &cancellables)
    }
    
    func handleCameraPreviews() async {
        let imageStream = camera.previewStream
            .map { $0.image }
        
        for await image in imageStream {
            Task { @MainActor in
                viewfinderImage = image
            }
        }
    }
}


fileprivate extension CIImage {
    var image: Image? {
        let ciContext = CIContext()
        guard let cgImage = ciContext.createCGImage(self, from: self.extent) else { return nil }
        // Set orientation to right so that the original landscape image is rotated to portrait?
        return Image(decorative: cgImage, scale: 1, orientation: .right)
    }
}
