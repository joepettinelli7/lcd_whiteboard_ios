//
//  CameraView.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/24/25.
//
import SwiftUI
import os.log


fileprivate let logger = Logger(subsystem: "com.lcd-whiteboard-org.lcd-whiteboard-ios", category: "Camera")


struct CameraView: View {
    
    @Environment(\.dismiss) var dismiss
    @StateObject private var model = CameraDataModel()
    private static let barHeightFactor = 0.15
    
    var body: some View {
        NavigationStack {
            GeometryReader {geometry in
                ZStack {
                    ViewFinderView(image: $model.viewfinderImage)
                        .overlay(alignment: .top) {
                            Color.black
                                .opacity(0.75)
                                .frame(height: geometry.size.height * Self.barHeightFactor)
                        }
                        .overlay(alignment: .bottom) {
                            Color.black
                                .opacity(0.75)
                                .frame(height: geometry.size.height * Self.barHeightFactor)
                        }
                        .overlay(alignment: .center) {
                            Color.clear
                                .frame(height: geometry.size.height * (1-(Self.barHeightFactor*2)))
                                .accessibilityElement()
                                .accessibilityLabel("View Finder")
                                .accessibilityAddTraits([.isImage])
                        }
                        .background(.black)
                    if let qrCode = model.scannedCode {
                        VStack {
                            Text("QR Code: \(qrCode)")
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.black.opacity(0.75))
                                .cornerRadius(10)
                                .padding(.top, 40)
                        }
                        .transition(.opacity)
                        .animation(.easeInOut, value: model.scannedCode)
                    }
                }
            }
            .task {
                await model.camera.start()
            }
            .onDisappear {
                model.camera.stop()
            }
            .onChange(of: model.scannedCode) {
                // TODO use two parameter action closure instead
                if model.scannedCode != nil {
                    logger.info("Found QR Code")
                }
            }
            .navigationTitle("Point camera at QR code")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(false)
            .ignoresSafeArea()
            .statusBar(hidden: true)
        }
    }
}
