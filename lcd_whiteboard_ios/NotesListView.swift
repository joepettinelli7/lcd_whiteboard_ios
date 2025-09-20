//
//  NotesListView.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/20/25.
//
import SwiftUI


class NotesListModel: ObservableObject {
    
    // Model to hold all notes in the NotesListView
    
    @Published var notesList: [NoteModel] = []
    
    var sorted: [NoteModel] {
        notesList.sorted{$0.date > $1.date}
    }
    
    init() {
        getNotes()
    }
    
    func getNotes() -> Void {
        // Get notes
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        // Convert string dates to Date objects
        let date1 = formatter.date(from: "2024-10-20") ?? Date()
        let date2 = formatter.date(from: "2023-05-15") ?? Date()
        let date3 = formatter.date(from: "2025-01-10") ?? Date()
        let note1 = NoteModel(name: "note1", date: date1)
        let note2 = NoteModel(name: "note2", date: date2)
        let note3 = NoteModel(name: "note3", date: date3)
        notesList.append(note1)
        notesList.append(note2)
        notesList.append(note3)
    }
    
    func deleteNote(index: IndexSet) -> Void {
        // Remove note at the index
        notesList.remove(atOffsets: index)
    }
    
    func addNote(newNote: NoteModel) -> Void {
        // Add new note to the list
        notesList.append(newNote)
    }
}


struct NoteRow: View {
    
    // The view for a single NoteModel within NotesListView
    
    var note: NoteModel
    
    var body: some View {
        HStack {
            Text(note.name)
                .bold()
            Spacer()
            Text(note.date.toString())
        }
    }
}


struct NotesListView: View {
    
    @StateObject var notes = NotesListModel()
    
    var body: some View {
        NavigationView {
            List {
                ForEach(notes.sorted) { note in
                    NavigationLink {
                        NoteView(note: note)
                            .navigationTitle(note.name)
                    } label: {
                        NoteRow(note: note)
                    }
                }
                .onDelete(perform: deleteNote)
            }
            .navigationTitle("Notes")
            .toolbar {
                ToolbarItem {
                    NavigationLink("Add") {
                        NoteEditor()
                            .environmentObject(notes)
                            .navigationTitle("Add Note")
                    }
                }
            }
        }
    }
    
    func deleteNote(indices: IndexSet) -> Void {
        // 1. Get note to delete from sorted list
        // 2. Use id of note to find the index of the note in the original notes list
        // 3. Delete the note from original notes list
        let notesToDelete = indices.map {notes.sorted[$0]}
        for note in notesToDelete {
            if let originalIndex = notes.notesList.firstIndex(where: {$0.id == note.id}) {
                notes.notesList.remove(at: originalIndex)
            }
        }
    }
}


#Preview {
    NotesListView()
}
