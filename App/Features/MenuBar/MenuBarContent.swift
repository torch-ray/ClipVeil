import AppKit
import SwiftUI

/// The menu that opens from ClipVeil's menu bar icon.
struct MenuBarContent: View {
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        ForEach(VeilModule.allCases) { module in
            ModuleToggle(module: module)
        }

        Divider()

        Button("Settings…") {
            // ClipVeil has no Dock icon, so bring it forward or the window opens behind other apps.
            NSApplication.shared.activate()
            openSettings()
        }
        .keyboardShortcut(",")

        Button("Quit ClipVeil") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
