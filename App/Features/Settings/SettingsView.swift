import SwiftUI

/// The Settings window: one tab per pane.
struct SettingsView: View {
    var body: some View {
        TabView {
            Tab("Modules", systemImage: "square.stack.3d.up") {
                ModulesPane()
            }
            Tab("About", systemImage: "info.circle") {
                AboutPane()
            }
        }
        .frame(width: 480)
        .scenePadding()
    }
}

#Preview {
    SettingsView()
        .environment(ModuleSettings.preview())
}
