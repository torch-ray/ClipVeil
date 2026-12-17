import Testing

@testable import ClipVeil

@Suite("VeilModule")
struct VeilModuleTests {
    @Test("Raw values never change, because users' settings are stored by them")
    func rawValuesAreStable() {
        #expect(VeilModule.allCases.map(\.rawValue) == ["promptVeil", "shotVeil", "envVault", "linkGuard"])
    }

    @Test("Modules that haven't shipped say which release brings them")
    func plannedModulesNameARelease() {
        for module in VeilModule.allCases {
            if case .planned(let release) = module.availability {
                #expect(release.hasPrefix("v"), "\(module) has release \(release)")
            }
        }
    }
}
