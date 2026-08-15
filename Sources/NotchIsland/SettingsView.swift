//
//  SettingsView.swift
//  NotchIsland
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: NotchViewModel
    @AppStorage("launchAtLogin") private var launchAtLogin = false

    var body: some View {
        Form {
            Section {
                Text(viewModel.hasNotch ? "Notch erkannt – Insel läuft direkt am Notch." : "Kein Notch erkannt – Insel läuft als schwebendes Fenster oben mittig.")
                    .foregroundColor(.secondary)
                    .font(.callout)
            }
            Section {
                Toggle("Bei Login starten", isOn: $launchAtLogin)
            }
        }
        .padding(20)
        .frame(width: 360)
    }
}
