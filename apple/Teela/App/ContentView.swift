//
//  ContentView.swift
//  Teela
//
//  Created by Panachai Sulsaksakul on 8/9/26.
//

import SwiftUI
import TeelaDesignSystem
import TeelaFeatures

struct ContentView: View {
    var body: some View {
        // Scaffolding. The gallery runs on a device so the row's height can be measured
        // against the real OS text-size setting — the one thing previews cannot show.
        // Replaced by TodayScreen in step 3.
        #if DEBUG
        TaskRowGallery()
        #else
        Color.system.bg.base.ignoresSafeArea()
        #endif
    }
}

#Preview {
    ContentView()
}
