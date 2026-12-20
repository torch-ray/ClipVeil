import SwiftUI

/// A switch for one module, wired to `ModuleSettings` from the environment.
///
/// Every module switch in the app goes through this view, so the rules live in one place:
/// a module that hasn't shipped yet can't be switched on.
struct ModuleToggle<Label: View>: View {
    @Environment(ModuleSettings.self) private var settings

    let module: VeilModule
    @ViewBuilder let label: Label

    var body: some View {
        Toggle(isOn: settings.binding(for: module)) {
            label
        }
        .disabled(!module.isAvailable)
    }
}

extension ModuleToggle where Label == ModuleLabel {
    /// A switch labeled with the module's icon and name.
    init(module: VeilModule) {
        self.init(module: module) { ModuleLabel(module: module) }
    }
}
