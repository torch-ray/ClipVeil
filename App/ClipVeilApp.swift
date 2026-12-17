import SwiftUI

/// Composition root: owns the app-wide state and hands it to every scene.
@main
struct ClipVeilApp: App {
    @State private var moduleSettings = ModuleSettings()

    var body: some Scene {
        MenuBarExtra("ClipVeil", systemImage: "eye.slash") {
            MenuBarContent()
                .environment(moduleSettings)
        }

        Settings {
            SettingsView()
                .environment(moduleSettings)
        }
    }
}
