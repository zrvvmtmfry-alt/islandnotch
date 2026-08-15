//
//  NotchView.swift
//  NotchIsland
//

import SwiftUI

struct NotchView: View {
    @EnvironmentObject var viewModel: NotchViewModel

    private var collapsedSize: CGSize {
        viewModel.hasNotch ? CGSize(width: 200, height: 32) : CGSize(width: 220, height: 36)
    }
    private let expandedSize = CGSize(width: 340, height: 150)

    var body: some View {
        VStack {
            ZStack {
                RoundedRectangle(cornerRadius: viewModel.isExpanded ? 28 : 18, style: .continuous)
                    .fill(Color.black)
                    .frame(
                        width: viewModel.isExpanded ? expandedSize.width : collapsedSize.width,
                        height: viewModel.isExpanded ? expandedSize.height : collapsedSize.height
                    )
                    .shadow(color: .black.opacity(0.35), radius: viewModel.isExpanded ? 18 : 4, y: 4)

                if viewModel.isExpanded {
                    ExpandedMusicView()
                        .frame(width: expandedSize.width - 24, height: expandedSize.height - 24)
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                } else {
                    CollapsedMusicView()
                        .frame(width: collapsedSize.width - 16, height: collapsedSize.height)
                        .transition(.opacity)
                }
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.75), value: viewModel.isExpanded)
            .onHover { hovering in
                if hovering {
                    viewModel.mouseEntered()
                } else {
                    viewModel.mouseExited()
                }
            }
            .onTapGesture {
                viewModel.toggleOnClick()
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }
}

// MARK: - Kollabierter Zustand (schmaler Streifen über dem Notch)

private struct CollapsedMusicView: View {
    @EnvironmentObject var viewModel: NotchViewModel

    var body: some View {
        let np = viewModel.nowPlaying.info
        HStack(spacing: 8) {
            AlbumArtView(image: np.artwork, size: 20)

            if np.title.isEmpty {
                Text("Keine Wiedergabe")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            } else {
                MarqueeText(text: "\(np.title) · \(np.artist)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white)
            }

            Spacer(minLength: 0)

            if np.isPlaying {
                PlayingIndicatorBars()
                    .frame(width: 14, height: 12)
            }
        }
        .padding(.horizontal, 8)
    }
}

// MARK: - Erweiterter Zustand (volle Dynamic Island mit Steuerung)

private struct ExpandedMusicView: View {
    @EnvironmentObject var viewModel: NotchViewModel

    var body: some View {
        let np = viewModel.nowPlaying.info

        VStack(spacing: 14) {
            HStack(spacing: 12) {
                AlbumArtView(image: np.artwork, size: 56)

                VStack(alignment: .leading, spacing: 4) {
                    Text(np.title.isEmpty ? "Keine Wiedergabe" : np.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(np.artist)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.white.opacity(0.65))
                        .lineLimit(1)
                    Text(np.source == .spotify ? "Spotify" : (np.source == .appleMusic ? "Apple Music" : ""))
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.white.opacity(0.4))
                }
                Spacer()
            }

            ProgressBar(
                progress: np.durationSeconds > 0 ? np.positionSeconds / np.durationSeconds : 0
            )
            .frame(height: 4)

            HStack(spacing: 28) {
                Button(action: { viewModel.nowPlaying.previous() }) {
                    Image(systemName: "backward.fill")
                }
                Button(action: { viewModel.nowPlaying.togglePlayPause() }) {
                    Image(systemName: np.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 20))
                }
                Button(action: { viewModel.nowPlaying.next() }) {
                    Image(systemName: "forward.fill")
                }
            }
            .buttonStyle(.plain)
            .foregroundColor(.white)
            .font(.system(size: 15))
        }
        .padding(.top, 4)
    }
}

// MARK: - Hilfskomponenten

private struct AlbumArtView: View {
    let image: NSImage?
    let size: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
            .fill(LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                if let image {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
                } else {
                    Image(systemName: "music.note")
                        .foregroundColor(.white.opacity(0.85))
                        .font(.system(size: size * 0.4))
                }
            }
            .frame(width: size, height: size)
    }
}

private struct ProgressBar: View {
    let progress: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.2))
                Capsule().fill(Color.white)
                    .frame(width: max(0, min(1, progress)) * geo.size.width)
            }
        }
    }
}

private struct PlayingIndicatorBars: View {
    @State private var animate = false

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(0..<3) { i in
                Capsule()
                    .fill(Color.white)
                    .frame(width: 2, height: animate ? CGFloat.random(in: 4...12) : 4)
                    .animation(
                        .easeInOut(duration: 0.4)
                        .repeatForever(autoreverses: true)
                        .delay(Double(i) * 0.15),
                        value: animate
                    )
            }
        }
        .onAppear { animate = true }
    }
}

/// Einfacher Lauftext für lange Titel im kollabierten Zustand.
private struct MarqueeText: View {
    let text: String

    var body: some View {
        Text(text)
            .lineLimit(1)
            .truncationMode(.tail)
    }
}
