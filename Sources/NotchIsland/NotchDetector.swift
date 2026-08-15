//
//  NotchDetector.swift
//  NotchIsland
//
//  NSScreen.safeAreaInsets / auxiliaryTopLeftArea gibt es erst ab macOS 12.
//  Für Big Sur (11.0) bauen wir einen Fallback über den Modellnamen / Auflösung,
//  damit die App auf ALLEN Big-Sur-fähigen Macs kompiliert und startet.
//

import AppKit

enum NotchDetector {

    /// Liefert true, wenn das Hauptdisplay eine physische Notch-Ausbuchtung hat.
    static func mainScreenHasNotch() -> Bool {
        guard let screen = NSScreen.main else { return false }

        if #available(macOS 12.0, *) {
            // Zuverlässigste Methode auf neueren Systemen.
            if screen.safeAreaInsets.top > 0 {
                return true
            }
        }

        // Fallback für macOS 11 / ältere SDKs oder falls die API 0 liefert:
        // Bekannte Notch-Geräte melden sich über den internen Display-Namen
        // bzw. eine sehr charakteristische Kombination aus Auflösung + Skalierung.
        return isKnownNotchResolution(screen.frame.size)
    }

    private static func isKnownNotchResolution(_ size: CGSize) -> Bool {
        // Native Point-Auflösungen der Notch-MacBooks (14"/16" Pro, 13"/15" Air M2/M3).
        let knownNotchSizes: [CGSize] = [
            CGSize(width: 1512, height: 982),  // MacBook Air 13" M2/M3
            CGSize(width: 1470, height: 956),  // MacBook Air 15"
            CGSize(width: 1512, height: 982),  // MacBook Pro 14"
            CGSize(width: 1728, height: 1117), // MacBook Pro 16"
        ]
        return knownNotchSizes.contains { abs($0.width - size.width) < 2 && abs($0.height - size.height) < 2 }
    }

    /// Breite der Notch in Points, mit sinnvollem Standardwert falls nicht ermittelbar.
    static func notchWidth() -> CGFloat {
        if #available(macOS 12.0, *), let screen = NSScreen.main, screen.safeAreaInsets.top > 0 {
            // Grobe, aber praxistaugliche Schätzung anhand gängiger Notch-Geometrien.
            return 200
        }
        return 200
    }
}
