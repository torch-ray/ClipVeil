import SwiftUI

/// Switches for every module, with what each one does.
struct ModulesPane: View {
    var body: some View {
        Form {
            Section {
                ForEach(VeilModule.allCases) { module in
                    ModuleToggle(module: module) {
                        ModuleDetailLabel(module: module)
                    }
                }
            } footer: {
                Text("Everything ClipVeil does happens on this Mac. It never connects to the internet.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}

#Preview {
    ModulesPane()
        .environment(ModuleSettings.preview())
        .frame(width: 480)
}
