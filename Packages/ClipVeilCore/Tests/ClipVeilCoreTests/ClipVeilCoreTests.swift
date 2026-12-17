import Testing

@testable import ClipVeilCore

// The detectors and their tests land in M1. Until then this keeps the test target, Xcode's test plan and CI wired up.
@Suite("ClipVeilCore")
struct ClipVeilCoreTests {
    @Test("Test target is wired up")
    func wiredUp() {
        #expect(Bool(true))
    }
}
