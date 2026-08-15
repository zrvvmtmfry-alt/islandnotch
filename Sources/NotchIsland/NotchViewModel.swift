//
//  NotchViewModel.swift
//  NotchIsland
//

import SwiftUI
import Combine

final class NotchViewModel: ObservableObject {
    @Published var isExpanded: Bool = false
    @Published var hasNotch: Bool = NotchDetector.mainScreenHasNotch()

    let nowPlaying = NowPlayingController()

    // Auto-Collapse, wenn die Maus die Insel längere Zeit verlässt.
    private var collapseWorkItem: DispatchWorkItem?

    func mouseEntered() {
        collapseWorkItem?.cancel()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
            isExpanded = true
        }
    }

    func mouseExited() {
        let workItem = DispatchWorkItem { [weak self] in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                self?.isExpanded = false
            }
        }
        collapseWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6, execute: workItem)
    }

    func toggleOnClick() {
        collapseWorkItem?.cancel()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
            isExpanded.toggle()
        }
    }
}
