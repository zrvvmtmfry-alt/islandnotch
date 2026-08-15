//
//  AppDelegate.swift
//  NotchIsland
//

import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {

    let viewModel = NotchViewModel()
    private var notchWindowController: NotchWindowController?
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menüleisten-Icon, damit die App auch ohne Dock-Icon erreichbar bleibt.
        NSApp.setActivationPolicy(.accessory)
        setupStatusItem()
        setupNotchWindow()
        viewModel.nowPlaying.startPolling()
    }

    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            button.image = NSImage(systemSymbolName: "music.note", accessibilityDescription: "NotchIsland")
        }
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Einstellungen…", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Beenden", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        item.menu = menu
        self.statusItem = item
    }

    @objc private func openSettings() {
        NSApp.activate(ignoringOtherApps: true)
        if #available(macOS 13.0, *) {
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        } else {
            NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
        }
    }

    private func setupNotchWindow() {
        let controller = NotchWindowController(viewModel: viewModel)
        controller.showWindow(nil)
        self.notchWindowController = controller
    }
}
