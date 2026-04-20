import ServiceManagement
import SwiftUI

struct SettingsView: View {
    var dismiss: () -> Void

    @AppStorage("launchAtLogin") private var launchAtLogin = false
    @AppStorage("globalHotkeyEnabled") private var globalHotkeyEnabled = true
    @AppStorage("refreshIntervalMinutes") private var refreshIntervalMinutes = 60

    private let refreshOptions = [15, 30, 60, 120]

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button(action: { withAnimation(.easeInOut(duration: 0.2)) { dismiss() } }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)

                Text("Settings")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)

            Divider()

            VStack(spacing: 16) {
                // Launch at Login
                settingsRow(
                    title: "Launch at Login",
                    subtitle: "Start FXBar when you log in"
                ) {
                    Toggle("", isOn: $launchAtLogin)
                        .toggleStyle(.switch)
                        .labelsHidden()
                        .onChange(of: launchAtLogin) { _, newValue in
                            setLaunchAtLogin(newValue)
                        }
                }

                Divider()

                // Global Keyboard Shortcut
                settingsRow(
                    title: "Keyboard Shortcut",
                    subtitle: "Press \u{2318}\u{21E7}X to toggle from anywhere"
                ) {
                    Toggle("", isOn: $globalHotkeyEnabled)
                        .toggleStyle(.switch)
                        .labelsHidden()
                        .onChange(of: globalHotkeyEnabled) { _, newValue in
                            if newValue {
                                GlobalHotkeyManager.shared.register {}
                            } else {
                                GlobalHotkeyManager.shared.unregister()
                            }
                        }
                }

                Divider()

                // Refresh interval
                settingsRow(
                    title: "Refresh Interval",
                    subtitle: "How often to fetch new rates"
                ) {
                    Picker("", selection: $refreshIntervalMinutes) {
                        ForEach(refreshOptions, id: \.self) { minutes in
                            Text(formatInterval(minutes)).tag(minutes)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 90)
                }

                Divider()

                // About + Quit
                HStack {
                    Text("FXBar v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                    Spacer()
                    Button("Quit FXBar") {
                        NSApplication.shared.terminate(nil)
                    }
                    .font(.system(size: 11, weight: .medium))
                    .buttonStyle(.plain)
                    .foregroundColor(.red.opacity(0.8))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .frame(width: 320)
        .onAppear {
            launchAtLogin = (SMAppService.mainApp.status == .enabled)
        }
    }

    // MARK: - Reusable settings row

    private func settingsRow<Content: View>(
        title: String,
        subtitle: String,
        @ViewBuilder trailing: () -> Content
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            trailing()
        }
    }

    // MARK: - Actions

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            launchAtLogin = (SMAppService.mainApp.status == .enabled)
        }
    }

    private func formatInterval(_ minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes) min"
        } else {
            let hours = minutes / 60
            return "\(hours) hr"
        }
    }
}
