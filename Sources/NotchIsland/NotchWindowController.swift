//
//  NotchWindowController.swift
//  NotchIsland
//

import AppKit
import SwiftUI

final class NotchWindowController: NSWindowController {

    private let viewModel: NotchViewModel

    init(viewModel: NotchViewModel) {
        self.viewModel = viewModel

        let collapsedWidth: CGFloat = 220
        let expandedHeight: CGFloat = 180
        let screenFrame = NSScreen.main?.frame ?? .zero

        let windowRect = NSRect(
            x: screenFrame.midX - collapsedWidth / 2,
            y: screenFrame.maxY - expandedHeight,
            width: collapsedWidth,
            height: expandedHeight
        )

        let window = NSWindow(
            contentRect: windowRect,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .statusBar + 1
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        window.ignoresMouseEvents = false
        window.isMovableByWindowBackground = false

        super.init(window: window)

        let contentView = NotchView()
            .environmentObject(viewModel)

        window.contentView = NSHostingView(rootView: contentView)

        repositionOnScreenChange()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) wird nicht unterstützt")
    }

    private func repositionOnScreenChange() {
        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.centerOnMainScreen()
        }
    }

    private func centerOnMainScreen() {
        guard let window = window, let screen = NSScreen.main else { return }
        let width = window.frame.width
        let newOrigin = NSPoint(
            x: screen.frame.midX - width / 2,
            y: screen.frame.maxY - window.frame.height
        )
        window.setFrameOrigin(newOrigin)
    }
}
