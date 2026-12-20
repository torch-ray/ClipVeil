# Enforcing "no network" with the App Sandbox

**Decision:** ClipVeil.app is sandboxed and ships without any network entitlement, so macOS blocks its connections. The promise doesn't depend on every line of code, or every dependency, behaving.

## What was measured

A small probe app, signed the same way with and without the sandbox, on macOS 26.6 (M4 Pro), December 2026:

| ClipVeil needs | No sandbox | Sandbox, no network entitlement |
| --- | --- | --- |
| TCP connect, UDP send, TCP listen | allowed | **blocked** (`EPERM`) |
| DNS lookup | allowed | **blocked** |
| `URLSession` request | allowed | **blocked** (`EPERM`) |
| Clipboard change count, frontmost app, global hotkey | works | works |
| Secure Enclave key agreement | works | works |
| Open `~/Desktop`, `~/Documents`, `~/Pictures` | not tested | blocked |
| Read the `com.apple.screencapture` settings | works | returns nothing |
| Offer a Mach service to an unsandboxed process | works | only if the name starts with the app's app group |

## What it costs

- **Shot Veil (M3)** can't look up where screenshots are saved. The user picks the folder once, and ClipVeil keeps access with a security-scoped bookmark.
- **Env Vault (M4)** scans only folders the user picks.
- **The CLI's XPC service (M4)** needs a name that starts with the app group, such as `<team ID>.com.torchray.ClipVeil`. Only the naming rule was tested here, not a full `NSXPCConnection`.

Folder bookmarks still need a hands-on check in M3, because granting access takes a click in an open panel.

## What it doesn't cover

- **The `clipveil` CLI isn't sandboxed.** `clipveil run -- npm run dev` starts the user's own command, and child processes inherit the sandbox, so the command would lose its network too. The CLI has to stay small and make no connections of its own.
- **Links the user clicks** open in their browser, which does connect.

## How it stays true

`NetworkIsolationTests` tries to connect from inside the app and expects "operation not permitted". The sandbox only applies to signed builds, so `make test` signs the app: with your team if `Signing.local.xcconfig` sets one, otherwise ad hoc, as on CI.

While testing, Xcode adds an entitlement that lets the app read every file. Tests therefore can't show that file access is blocked.
