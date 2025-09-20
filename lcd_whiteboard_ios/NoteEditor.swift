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
    
    var body: some View {
        Form {
            Section("Name") {
                TextField("Name", text: $newNote.name)
            }
            Button("Done") {
                notes.addNote(newNote: newNote)
                dismiss()
            }
        }
    }
}


#Preview {
    NoteEditor()
        .environmentObject(NotesListModel())
}
