import ClipVeilVault
import SwiftUI

/// Version, this Mac's capabilities, and where the source lives.
struct AboutPane: View {
    var body: some View {
        Form {
            Section {
                LabeledContent("Version", value: AppInfo.versionDescription)
            }

            Section("This Mac") {
                LabeledContent("Secure Enclave") {
                    ClipVeilVault.isSecureEnclaveAvailable ? Text("Available") : Text("Not available")
                }
            }

            Section {
                Link("Source code on GitHub", destination: AppInfo.repositoryURL)
            }
        }
        .formStyle(.grouped)
    }
}

#Preview {
    AboutPane()
        .frame(width: 480)
}
