//
//  NoteModel.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/20/25.
//
import SwiftUI


struct NoteModel: Identifiable {
    // Data for a single note
    var name: String
    var id: UUID = UUID()
    var date: Date = Date()
    var images: [Image] = [
        Image("top_left"),
        Image("top_right"),
        Image("bottom_left"),
        Image("bottom_right")
    ]
}


extension Date {
    // Extend date to format string as yyyy-mm-dd
    func toString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }
}
