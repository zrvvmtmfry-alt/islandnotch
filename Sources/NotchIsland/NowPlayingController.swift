//
//  NowPlayingController.swift
//  NotchIsland
//
//  Steuert Wiedergabe & liest Titel-Infos über AppleScript (öffentliche,
//  von Apple Music / Spotify bereitgestellte Scripting-Schnittstellen).
//

import AppKit
import Combine
import SwiftUI

enum MusicSource: String {
    case appleMusic = "Music"
    case spotify = "Spotify"
    case none
}

struct NowPlayingInfo: Equatable {
    var title: String = ""
    var artist: String = ""
    var album: String = ""
    var isPlaying: Bool = false
    var positionSeconds: Double = 0
    var durationSeconds: Double = 0
    var source: MusicSource = .none
    var artwork: NSImage? = nil

    static func == (lhs: NowPlayingInfo, rhs: NowPlayingInfo) -> Bool {
        lhs.title == rhs.title &&
        lhs.artist == rhs.artist &&
        lhs.isPlaying == rhs.isPlaying &&
        lhs.source == rhs.source
    }
}

final class NowPlayingController: ObservableObject {
    @Published var info = NowPlayingInfo()

    private var timer: Timer?

    func startPolling() {
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.refresh()
        }
    }

    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Steuerung

    func togglePlayPause() {
        runScript(for: currentActiveSource(), command: "playpause")
        refresh()
    }

    func next() {
        runScript(for: currentActiveSource(), command: "next track")
        refresh()
    }

    func previous() {
        runScript(for: currentActiveSource(), command: "previous track")
        refresh()
    }

    // MARK: - Abfrage

    private func currentActiveSource() -> MusicSource {
        if isAppRunning("Spotify") && isPlayingIn(.spotify) {
            return .spotify
        }
        if isAppRunning("Music") {
            return .appleMusic
        }
        if isAppRunning("Spotify") {
            return .spotify
        }
        return .none
    }

    private func refresh() {
        let source = currentActiveSource()
        guard source != .none else {
            DispatchQueue.main.async { self.info = NowPlayingInfo() }
            return
        }

        let script: String
        switch source {
        case .appleMusic:
            script = """
            tell application "Music"
                if player state is playing or player state is paused then
                    set t to name of current track
                    set a to artist of current track
                    set al to album of current track
                    set p to player position
                    set d to duration of current track
                    set isPlaying to (player state is playing)
                    return t & "||" & a & "||" & al & "||" & (p as string) & "||" & (d as string) & "||" & (isPlaying as string)
                end if
            end tell
            """
        case .spotify:
            script = """
            tell application "Spotify"
                if player state is playing or player state is paused then
                    set t to name of current track
                    set a to artist of current track
                    set al to album of current track
                    set p to player position
                    set d to (duration of current track) / 1000
                    set isPlaying to (player state is playing)
                    return t & "||" & a & "||" & al & "||" & (p as string) & "||" & (d as string) & "||" & (isPlaying as string)
                end if
            end tell
            """
        case .none:
            return
        }

        guard let result = runAppleScript(script) else { return }
        let parts = result.components(separatedBy: "||")
        guard parts.count == 6 else { return }

        let newInfo = NowPlayingInfo(
            title: parts[0],
            artist: parts[1],
            album: parts[2],
            isPlaying: parts[5].trimmingCharacters(in: .whitespaces) == "true",
            positionSeconds: Double(parts[3]) ?? 0,
            durationSeconds: Double(parts[4]) ?? 0,
            source: source,
            artwork: nil
        )

        DispatchQueue.main.async {
            self.info = newInfo
        }
    }

    private func runScript(for source: MusicSource, command: String) {
        guard source != .none else { return }
        let script = "tell application \"\(source.rawValue)\" to \(command)"
        _ = runAppleScript(script)
    }

    private func isPlayingIn(_ source: MusicSource) -> Bool {
        let script = "tell application \"\(source.rawValue)\" to player state as string"
        return runAppleScript(script) == "playing"
    }

    private func isAppRunning(_ bundleName: String) -> Bool {
        NSWorkspace.shared.runningApplications.contains {
            $0.localizedName == bundleName
        }
    }

    @discardableResult
    private func runAppleScript(_ source: String) -> String? {
        var error: NSDictionary?
        guard let script = NSAppleScript(source: source) else { return nil }
        let output = script.executeAndReturnError(&error)
        if error != nil { return nil }
        return output.stringValue
    }
}
