//
//  ContentView.swift
//  Teela
//
//  Created by Panachai Sulsaksakul on 8/9/26.
//

import SwiftUI
import TeelaDesignSystem

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Spacer().frame(height: Spacing.lg)
            Text("Hello, world!")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
