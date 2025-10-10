//
//  ViewFinderView.swift
//  lcd_whiteboard_ios
//
//  Created by Joe Pettinelli on 9/23/25.
//
import SwiftUI


struct ViewFinderView: View {
    
    // Display preview images stream in this view
    
    @Binding var image: Image?
    
    var body: some View {
        GeometryReader { geometry in
            if let image = image {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
            }
        }
    }
}


#Preview {
    ViewFinderView(image: .constant(Image(systemName: "Pencil")))
}
