//
//  TeelaApp.swift
//  Teela
//
//  Created by Panachai Sulsaksakul on 8/9/26.
//

import SwiftUI
import TeelaDesignSystem

@main
struct TeelaApp: App {
    init() {
        CrashReporting.start()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .teelaTypeScaleCap()
        }
    }
}
