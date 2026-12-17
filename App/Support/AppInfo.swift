import Foundation

/// Facts about this build of ClipVeil.
enum AppInfo {
    static let repositoryURL = URL(string: "https://github.com/torch-ray/ClipVeil")!

    /// Marketing version and build number from Info.plist, e.g. "0.0.1 (1)".
    static var versionDescription: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }
}
