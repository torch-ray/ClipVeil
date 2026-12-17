import Foundation
import Testing

@testable import ClipVeil

@Suite("ModuleSettings")
struct ModuleSettingsTests {
    @Test("Every module starts switched off")
    func startsDisabled() throws {
        try withScratchDefaults { defaults in
            let settings = ModuleSettings(defaults: defaults)
            for module in VeilModule.allCases {
                #expect(!settings.isEnabled(module))
            }
        }
    }

    @Test("A switched-on module stays on after relaunch")
    func persistsAcrossInstances() throws {
        try withScratchDefaults { defaults in
            ModuleSettings(defaults: defaults).setEnabled(true, for: .promptVeil)

            let relaunched = ModuleSettings(defaults: defaults)
            #expect(relaunched.isEnabled(.promptVeil))
            #expect(!relaunched.isEnabled(.shotVeil))
        }
    }

    @Test("Switching a module off removes it")
    func disabling() throws {
        try withScratchDefaults { defaults in
            let settings = ModuleSettings(defaults: defaults)
            settings.setEnabled(true, for: .linkGuard)
            settings.setEnabled(false, for: .linkGuard)

            #expect(settings.enabledModules.isEmpty)
            #expect(ModuleSettings(defaults: defaults).enabledModules.isEmpty)
        }
    }

    @Test("Values from other versions of ClipVeil are ignored")
    func ignoresUnknownValues() throws {
        try withScratchDefaults { defaults in
            defaults.set(["envVault", "retiredModule"], forKey: ModuleSettings.storageKey)

            #expect(ModuleSettings(defaults: defaults).enabledModules == [.envVault])
        }
    }
}

/// Runs `body` with a `UserDefaults` domain of its own, deleted afterwards.
private func withScratchDefaults(_ body: (UserDefaults) throws -> Void) throws {
    let suiteName = "ClipVeilTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { defaults.removePersistentDomain(forName: suiteName) }
    try body(defaults)
}
