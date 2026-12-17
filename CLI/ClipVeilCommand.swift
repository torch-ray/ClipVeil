import ArgumentParser
import Foundation

/// `clipveil`: ClipVeil's command-line companion, shipped inside ClipVeil.app.
@main
struct ClipVeilCommand: ParsableCommand {
    static var configuration: CommandConfiguration {
        CommandConfiguration(
            commandName: "clipveil",
            abstract: "ClipVeil's command-line companion.",
            discussion: """
                Coming in v0.3 with Env Vault:
                  clipveil run -- <command>   Run a command with vault secrets, after Touch ID
                  clipveil scan [<path>]      Find plaintext secrets in a folder
                """,
            version: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "dev"
        )
    }
}
