import Testing

@testable import ClipVeilVault

// The vault and its tests land in M4. Until then this keeps the test target, Xcode's test plan and CI wired up.
@Suite("ClipVeilVault")
struct ClipVeilVaultTests {
    @Test("Test target is wired up")
    func wiredUp() {
        #expect(Bool(true))
    }
}
