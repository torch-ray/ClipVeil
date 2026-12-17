import SwiftUI

/// A small capsule saying which release brings a module. Shows nothing once the module is available.
struct AvailabilityBadge: View {
    let availability: VeilModule.Availability

    var body: some View {
        if case .planned(let release) = availability {
            Text("Coming in \(release)")
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(.quaternary, in: .capsule)
        }
    }
}

#Preview {
    VStack(alignment: .leading) {
        AvailabilityBadge(availability: .planned(release: "v0.1"))
        AvailabilityBadge(availability: .available)
    }
    .padding()
}
