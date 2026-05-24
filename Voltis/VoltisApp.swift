//
//  VoltisApp.swift
//  Voltis
//

import SwiftUI

@main
struct VoltisApp: App {

    @AppStorage("isDarkMode") private var isDarkMode = false

    // Single FocusManager instance shared across all views
    @StateObject private var focusManager = FocusManager.shared

    var body: some Scene {
        WindowGroup {
            SplashView()
                .environmentObject(focusManager)
                .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
}
