import Foundation

/// One of the four things ClipVeil watches over. Each can be turned on or off on its own.
///
/// Raw values are persisted in the user's settings, so never rename them.
nonisolated enum VeilModule: String, CaseIterable, Identifiable, Sendable {
    case promptVeil
    case shotVeil
    case envVault
    case linkGuard

    /// Whether a module ships in this build, or which release brings it.
    enum Availability: Hashable, Sendable {
        case available
        case planned(release: String)
    }

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .promptVeil: "Prompt Veil"
        case .shotVeil: "Shot Veil"
        case .envVault: "Env Vault"
        case .linkGuard: "Link Guard"
        }
    }

    var summary: LocalizedStringResource {
        switch self {
        case .promptVeil: "Mask secrets in copied text before it reaches AI chats"
        case .shotVeil: "Find and redact sensitive data in screenshots"
        case .envVault: "Keep .env secrets behind Touch ID"
        case .linkGuard: "Check links and QR codes before you open them"
        }
    }

    /// SF Symbol name.
    var systemImage: String {
        switch self {
        case .promptVeil: "text.badge.checkmark"
        case .shotVeil: "photo.badge.checkmark"
        case .envVault: "lock.rectangle.stack"
        case .linkGuard: "link"
        }
    }

    /// Follows the release plan in docs/ROADMAP.md. Switch a module to `.available` in the release that ships it.
    var availability: Availability {
        switch self {
        case .promptVeil: .planned(release: "v0.1")
        case .shotVeil: .planned(release: "v0.2")
        case .envVault: .planned(release: "v0.3")
        case .linkGuard: .planned(release: "v0.4")
        }
    }

    var isAvailable: Bool { availability == .available }
}
