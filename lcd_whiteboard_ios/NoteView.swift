//
//  NoteView.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/20/25.
//
import SwiftUI


struct ZoomablePannableView<Content: View>: View {
    
    // Zoomable and pannable view to wrap the NoteView
    
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    let content: () -> Content
    
    var body: some View {
        content()
            .scaleEffect(scale)
            .offset(offset)
            .gesture(
                SimultaneousGesture(
                    MagnificationGesture()
                        .onChanged {
                            value in scale = lastScale * value
                        }
                        .onEnded {
                            _ in lastScale = scale
                        },
                    DragGesture()
                        .onChanged {
                            value in offset = CGSize(width: lastOffset.width + value.translation.width, height: lastOffset.height + value.translation.height)
                        }
                        .onEnded {value in lastOffset = offset}
                )
            )
            .animation(.easeInOut(duration: 0.2), value: scale)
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
