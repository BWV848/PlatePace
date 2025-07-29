//
//  PlatePaceApp.swift
//  PlatePace
//
//  Created by leuco on 2025/6/26.
//

import SwiftUI
import SwiftData

@main
struct PlatePaceApp: App {
    @StateObject private var settings = ChewingParameters()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
        }
        .modelContainer(for: [Record.self, ChewingMode.self])
    }
}
