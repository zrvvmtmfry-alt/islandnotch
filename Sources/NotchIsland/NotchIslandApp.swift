//
//  NotchIslandApp.swift
//  NotchIsland
//
//  Eigenständige Notch-Utility-App (inspiriert von, aber nicht identisch mit NotchBox).
//  Deployment Target: macOS 11.0 (Big Sur) und höher.
//  Auf Geräten OHNE Notch (also praktisch allen Big-Sur-tauglichen Macs) läuft die App
//  automatisch als schlanke Menüleisten-App im Fallback-Modus.
//

import SwiftUI
import AppKit

@main
struct NotchIslandApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Wir brauchen kein normales Fenster - alles läuft über den
        // NotchWindowController bzw. das Menüleisten-Icon im AppDelegate.
        Settings {
            SettingsView()
                .environmentObject(appDelegate.viewModel)
        }
    }
}
