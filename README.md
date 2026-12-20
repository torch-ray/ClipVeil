<div align="center">

# ClipVeil

**Veil what leaves your Mac.**

A privacy-first macOS menu bar app that catches secrets and personal data on their way out:
in your clipboard, in your screenshots, in your `.env` files and behind the links you're about to open.
Everything runs on your Mac. No servers, no accounts, no telemetry.

![CI](https://github.com/torch-ray/ClipVeil/actions/workflows/ci.yml/badge.svg)
![macOS 26+](https://img.shields.io/badge/macOS-26%2B-000000?logo=apple&logoColor=white)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)
![Status: early development](https://img.shields.io/badge/status-early%20development-orange)

English · [한국어](README.ko.md)

</div>

> [!NOTE]
> ClipVeil is in early development and there is nothing to install yet.
> See the [roadmap](docs/ROADMAP.md) for what's being built and in what order.

## Why

- You paste a stack trace into ChatGPT, and the API key in it goes along.
- You send a screenshot to a teammate with a customer's phone number in the corner.
- Your `.env` files have been sitting in plaintext in `~/projects` for years.
- You scan a QR code that opens `paypa1.com` instead of `paypal.com`.

ClipVeil sits between you and those mistakes, and it never sends your data anywhere to do it.

## Features

ClipVeil is one menu bar app with four modules. Each one can be turned on or off.

### 🔑 Prompt Veil: mask secrets before they reach AI chats

ClipVeil finds API keys, tokens, emails, names and your own internal code names in the text you copy, and swaps them for typed placeholders. When you copy the AI's answer back, it puts the originals back in.

```text
You copy:      curl -H "Authorization: Bearer ghp_••••••••" https://build.acme-internal.io  # ask jane@acme.com
AI sees:       curl -H "Authorization: Bearer API_KEY_1" https://HOST_1  # ask EMAIL_1
You paste back: the AI's fix, with API_KEY_1 / HOST_1 / EMAIL_1 restored to the real values
```

- Built-in detectors for common key formats (AWS, GitHub, Slack, Stripe, OpenAI, Anthropic, Google, JWT, PEM private keys…), high-entropy strings, emails, phone numbers, card numbers (Luhn-checked) and Korean resident registration numbers (birth-date validated)
- Your own dictionary of company names, code names and people to always mask
- Optional AI-assisted detection with Apple's on-device Foundation Models for names and code names that no regex can catch
- Placeholder ↔ original mappings live in memory for the session and are never written to disk in plaintext

### 🖼 Shot Veil: auto-redact screenshots

When you take a screenshot, ClipVeil reads it with on-device OCR (Apple Vision, Korean and English), finds account numbers, phone numbers, tokens and emails, and offers to redact them in one click.

- Works on screenshot files and on screenshots copied straight to the clipboard
- Solid redaction by default, because blur and pixelation [can sometimes be reversed](https://github.com/BishopFox/unredacter)
- Toggle individual boxes before saving, and strip metadata on export

### 🔐 Env Vault: Touch ID for your `.env`

ClipVeil finds plaintext `.env` files and API keys in your projects, moves them into a vault whose key lives in the Secure Enclave, and injects them only into the process that needs them, after Touch ID.

```bash
clipveil run -- npm run dev    # Touch ID → secrets exist only in this process's environment
```

- Vault key wrapped by a Secure Enclave key that never leaves the chip
- The `clipveil` CLI talks to the app over XPC, and the app checks the CLI's code signature
- `clipveil scan` to find plaintext secrets in a folder, or before a commit

### 🛡 Link Guard: check links and QR codes before you open them

ClipVeil checks a link before you open it, from Safari, the clipboard or a QR code in an image, and warns you about lookalike domains and tricky redirects.

- Typosquatting (`paypa1.com`), homoglyphs (`аpple.com` with a Cyrillic `а`), brand-in-subdomain tricks (`paypal.com.secure-login.xyz`) and `user@host` URL tricks
- Shortened links labelled with their service when it's fixed (`youtu.be` is always YouTube) and shown as "destination unknown" when it isn't (`bit.ly`)
- Target URLs hidden in redirect parameters (`?url=…`) pulled out and checked
- Fully offline: every verdict comes from the link itself, so checking a link never tells its owner that you received it

## Privacy

- **On-device only.** Detection uses rules and validators, Apple Vision and Apple's on-device language model. ClipVeil has no server to send anything to.
- **No telemetry.** No analytics, no crash reporters phoning home, no account.
- **Secrets stay secret.** Masking maps live in memory. Vault contents are encrypted with a key that only this Mac's Secure Enclave can unwrap.
- **No network at all.** ClipVeil never connects to the internet: not to a server, not to check a link, not to look for updates. New versions come through Homebrew or GitHub Releases.
- **Open source**, so you can check all of the above yourself.

## Requirements

- macOS 26 Tahoe or later
- Apple silicon with Apple Intelligence turned on, for AI-assisted detection (everything else works without it)
- Touch ID, or your Mac's password, for Env Vault

## Installation

Coming with the first release (v0.1). The plan is:

```bash
brew install --cask torch-ray/tap/clipveil
```

or a notarized DMG from [GitHub Releases](https://github.com/torch-ray/ClipVeil/releases).

## Building from source

Requires Xcode 27 or later.

```bash
git clone https://github.com/torch-ray/ClipVeil.git
cd ClipVeil
cp Config/Signing.local.xcconfig.example Config/Signing.local.xcconfig
```

Put your Apple developer team ID in `Config/Signing.local.xcconfig` (it's git-ignored), then open the project and run the `ClipVeil` scheme:

```bash
open ClipVeil.xcodeproj
```

Press ⌘U in Xcode to run every test, app and packages. From the terminal, `make` runs what CI runs:

```bash
make check     # lint, test and build, exactly like CI
make test      # every test, app and packages
make format    # fix formatting with swift-format
```

### Layout

```text
ClipVeil/
├── App/                      # SwiftUI menu bar app
│   ├── Models/               # plain value types, e.g. VeilModule
│   ├── State/                # observable app state, e.g. ModuleSettings
│   ├── Components/           # small reusable views
│   ├── Features/             # screens: menu bar, settings
│   └── Support/              # build info and constants
├── AppTests/                 # Swift Testing unit tests for the app
├── CLI/                      # `clipveil` command, shipped in ClipVeil.app/Contents/Helpers
├── Config/                   # build settings (.xcconfig) and your local signing settings
├── Packages/
│   ├── ClipVeilCore/         # detectors, placeholder sessions, URL analysis (pure Swift, testable)
│   └── ClipVeilVault/        # CryptoKit + Secure Enclave vault
├── Extensions/
│   └── SafariLinkGuard/      # Safari Web Extension (M5)
└── docs/
    └── ROADMAP.md
```

## Roadmap

| Milestone | What ships |
| --- | --- |
| M0 | Project scaffold, CI, technical spikes |
| M1 | Detection engine (`ClipVeilCore`) |
| M2 · v0.1 | **Prompt Veil**, plus the first public release |
| M3 · v0.2 | **Shot Veil** |
| M4 · v0.3 | **Env Vault** + `clipveil` CLI |
| M5 · v0.4 | **Link Guard** + Safari extension |
| M6 · v1.0 | Polish, threat model, localization |
| M7 | iPhone companion: camera QR scanner, share sheet |

Details, design notes and open questions are in [docs/ROADMAP.md](docs/ROADMAP.md).

## Contributing

ClipVeil is early, so ideas and bug reports are the most useful contributions right now. Please open an issue.

Found a security problem? Please report it privately through GitHub's private vulnerability reporting (the **Security** tab) instead of opening a public issue.

## License

[MIT](LICENSE) © 2026 WooSeok Suh
