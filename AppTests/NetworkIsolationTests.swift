import Foundation
import Testing

/// ClipVeil promises to make no network connections. The App Sandbox enforces it, and this test
/// fails if the app ever gains the network entitlement or loses the sandbox.
struct NetworkIsolationTests {
    @Test("macOS refuses outgoing connections")
    func outgoingConnectionsAreRefused() async throws {
        // Loopback, so nothing leaves the Mac even if the sandbox is off. Nothing listens on port 1:
        // an unsandboxed app gets "connection refused" here, a sandboxed one "operation not permitted".
        let url = try #require(URL(string: "https://127.0.0.1:1"))

        let error = await #expect(throws: POSIXError.self) {
            try await URLSession.shared.data(from: url)
        }
        #expect(error?.code == .EPERM)
    }
}
