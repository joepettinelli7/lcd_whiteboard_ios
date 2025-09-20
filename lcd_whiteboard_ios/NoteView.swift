//
//  NoteView.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/20/25.
//
import SwiftUI


struct NoteView: View {
    
    let note: NoteModel
    
    var body: some View {
        VStack {
            HStack {
                note.images[0]
                note.images[1]
            }
            HStack {
                note.images[2]
                note.images[3]
            }
        }
    }
}


#Preview {
    let preview_note = NoteModel(name: "preview")
    NoteView(note: preview_note)
}
