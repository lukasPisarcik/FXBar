import SwiftUI

@main
struct FXBarApp: App {
    @State private var viewModel = ConverterViewModel()
    @AppStorage("globalHotkeyEnabled") private var globalHotkeyEnabled = true

    var body: some Scene {
        MenuBarExtra {
            ConverterView(viewModel: viewModel)
        } label: {
            Image(systemName: "dollarsign.arrow.circlepath")
        }
        .menuBarExtraStyle(.window)
        .onChange(of: globalHotkeyEnabled) { _, enabled in
            if enabled {
                GlobalHotkeyManager.shared.register {}
            } else {
                GlobalHotkeyManager.shared.unregister()
            }
        }
    }

    init() {
        if globalHotkeyEnabled {
            GlobalHotkeyManager.shared.register {}
        }
    }
}
