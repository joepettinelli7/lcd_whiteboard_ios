//
//  NoteView.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/20/25.
//
import SwiftUI


struct SizePreferenceKey: PreferenceKey {
    // PreferenceKey to get the size of the view
    static var defaultValue: CGSize = .zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}


extension View {
    // Extension used to read the size of the geometry and view
    func readingSize(_ onChange: @escaping (CGSize) -> Void) -> some View {
        background(
            GeometryReader { geometry in
                Color.clear
                    .preference(key: SizePreferenceKey.self, value: geometry.size)
            }
        )
        .onPreferenceChange(SizePreferenceKey.self, perform: onChange)
    }
}


struct ZoomablePannableView<Content: View>: View {
    
    // Zoomable and pannable view to wrap the NoteView
    
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @State private var didSetInitialOffset  = false
    @State private var contentSize: CGSize = .zero
    
    let content: () -> Content
    
    var body: some View {
        GeometryReader { containerGeometry in
            ZStack {
                content()
                    .readingSize { size in
                        contentSize = size
                        centerContentIfNeeded(containerSize: containerGeometry.size, contentSize: size)
                    }
                    .scaleEffect(scale)
                    .offset(offset)
                    .gesture(
                        SimultaneousGesture(
                            MagnificationGesture()
                                .onChanged { value in
                                    scale = lastScale * value
                                }
                                .onEnded { _ in
                                    lastScale = scale
                                },
                            DragGesture()
                                .onChanged { value in
                                    
                                    offset = CGSize(
                                        width: lastOffset.width + value.translation.width,
                                        height: lastOffset.height + value.translation.height
                                    )
                                }
                                .onEnded { value in
                                    lastOffset = offset
                                }
                        )
                    )
                    .animation(.easeInOut(duration: 0.2), value: scale)
            }
        }
    }
    
    private func centerContentIfNeeded(containerSize: CGSize, contentSize: CGSize) -> Void {
        // Center the content in the view
        guard !didSetInitialOffset else {return}
        let dx = (containerSize.width - contentSize.width * scale) / 2
        let dy = (containerSize.height - contentSize.height * scale) / 2
        offset = CGSize(width: dx, height: dy)
        lastOffset = offset
        didSetInitialOffset = true
    }
}


struct NoteView: View {
    
    let note: NoteModel
    
    var body: some View {
        ZoomablePannableView {
            VStack(spacing: 0){
                HStack(spacing: 0) {
                    note.images[0]
                    note.images[1]
                }
                HStack(spacing: 0) {
                    note.images[2]
                    note.images[3]
                }
            }
        }
    }
}


#Preview {
    let preview_note = NoteModel(name: "preview")
    ZoomablePannableView {
        NoteView(note: preview_note)
    }
}
