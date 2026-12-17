import SwiftUI

extension ModuleSettings {
    /// A two-way binding to one module's switch, for SwiftUI controls.
    func binding(for module: VeilModule) -> Binding<Bool> {
        Binding(
            get: { self.isEnabled(module) },
            set: { self.setEnabled($0, for: module) }
        )
    }
}

extension ModuleSettings {
    /// Settings stored in a throwaway defaults domain, for SwiftUI previews.
    static func preview(enabling modules: Set<VeilModule> = []) -> ModuleSettings {
        let suiteName = "ClipVeil.preview.\(UUID().uuidString)"
        let settings = ModuleSettings(defaults: UserDefaults(suiteName: suiteName) ?? .standard)
        for module in modules {
            settings.setEnabled(true, for: module)
        }
        return settings
    }
}
