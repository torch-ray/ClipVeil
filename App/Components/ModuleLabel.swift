import SwiftUI

/// A module's icon and name.
struct ModuleLabel: View {
    let module: VeilModule

    var body: some View {
        Label {
            Text(module.title)
        } icon: {
            Image(systemName: module.systemImage)
        }
    }
}

/// A module's icon and name, plus what it does and when it arrives. For rows with room to spare.
struct ModuleDetailLabel: View {
    let module: VeilModule

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                ModuleLabel(module: module)
                AvailabilityBadge(availability: module.availability)
            }
            Text(module.summary)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview("Labels") {
    Form {
        ForEach(VeilModule.allCases) { module in
            ModuleDetailLabel(module: module)
        }
    }
    .formStyle(.grouped)
    .frame(width: 420)
}
