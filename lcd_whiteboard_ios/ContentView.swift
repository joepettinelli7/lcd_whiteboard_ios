//
//  ContentView.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/20/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            NotesListView()
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
