import Foundation
import Observation

/// Which modules the user has switched on, saved in `UserDefaults`.
///
/// The single source of truth for module switches: the menu and Settings read and write it here,
/// and each module's service will observe it to start and stop.
@Observable
final class ModuleSettings {
    static let storageKey = "enabledModules"

    private(set) var enabledModules: Set<VeilModule>

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.stringArray(forKey: Self.storageKey) ?? []
        enabledModules = Set(stored.compactMap(VeilModule.init(rawValue:)))
    }

    func isEnabled(_ module: VeilModule) -> Bool {
        enabledModules.contains(module)
    }

    func setEnabled(_ isEnabled: Bool, for module: VeilModule) {
        if isEnabled {
            enabledModules.insert(module)
        } else {
            enabledModules.remove(module)
        }
        defaults.set(enabledModules.map(\.rawValue).sorted(), forKey: Self.storageKey)
    }
}
