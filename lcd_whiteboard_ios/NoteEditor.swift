//
//  NoteEditor.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/20/25.
//
import SwiftUI


struct NoteEditor: View {
    
    // View to create a new note
    
    @Environment(\.dismiss) var dismiss
    @State var newNote: NoteModel = NoteModel(name: "")
    @EnvironmentObject var notes: NotesListModel
    @State private var isShowingCamera = false
    
    var body: some View {
        Form {
            Section("Name") {
                TextField("Name", text: $newNote.name)
            }
            NavigationLink("Scan QR Code") {
                CameraView()
            }
            Button("Done") {
                notes.addNote(newNote: newNote)
                dismiss()
            }
        }
        .fullScreenCover(isPresented: $isShowingCamera) {
            CameraView()
        }
    }
}


#Preview {
    NoteEditor()
        .environmentObject(NotesListModel())
}
