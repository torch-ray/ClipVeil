# ClipVeil Roadmap

This is the working plan: what gets built, in what order, and what has to be figured out along the way.
Checkboxes are updated as work lands.

## Principles

1. **Nothing leaves the Mac.** No servers, no accounts, no telemetry, and no network access at all. A feature that would need the network is out of scope.
2. **One engine, many surfaces.** Clipboard text, OCR'd screenshots, `.env` files and URLs all go through the same detection core, so every improvement compounds.
3. **Safe defaults over clever defaults.** Solid redaction over blur, warn over silently block, ask before touching files.
4. **Show the work.** Every milestone ships with tests, a short demo, and a design note explaining the trade-offs.

## Decisions so far

| Topic | Decision |
| --- | --- |
| Platform | macOS first. iPhone companion after v1.0 (M7) |
| Minimum OS | macOS 26 Tahoe |
| Language / UI | Swift 6, SwiftUI (`MenuBarExtra`), AppKit where SwiftUI falls short |
| Distribution | Notarized DMG on GitHub Releases + Homebrew cask in `torch-ray/homebrew-tap`. No Mac App Store for now |
| Network | None. ClipVeil makes no network connections, including link checks and update checks |
| Price | Free and open source (MIT) |
| Docs | `README.md` in English, `README.ko.md` in Korean, design docs in English |

## Architecture

```mermaid
flowchart LR
  subgraph App["ClipVeil.app (menu bar)"]
    PV["Prompt Veil"]
    SV["Shot Veil"]
    EV["Env Vault"]
    LG["Link Guard"]
  end
  Core[["ClipVeilCore<br/>detectors · placeholder sessions · URL analysis"]]
  Vault[["ClipVeilVault<br/>CryptoKit · Secure Enclave · Keychain"]]
  CLI["clipveil CLI"]
  Safari["Safari Web Extension"]

  PV --> Core
  SV --> Core
  LG --> Core
  EV --> Vault
  EV --> Core
  CLI -- "XPC + code-signing check" --> EV
  Safari -- "native messaging" --> LG
```

- **ClipVeilCore** is a pure Swift package with no AppKit, so it's unit-testable on its own and reusable for iOS in M7.
- **ClipVeilVault** holds everything crypto: Secure Enclave key handling, key wrapping, vault file format.
- **The app** owns UI, permissions, clipboard polling, file watching and the XPC listener.
- **The CLI** is embedded in the app bundle and installed by the Homebrew cask's `binary` stanza.

## Milestones

Sizes are relative (S/M/L), not dates.

### M0: Foundation (S)

Goal: an empty but real app that builds, tests and runs in CI, plus answers to the riskiest unknowns.

- [x] Xcode project: menu bar app target, `ClipVeilCore` and `ClipVeilVault` local packages, CLI target
- [x] `MenuBarExtra` shell with module toggles and a Settings window
- [x] Signing via `Config/*.xcconfig` with a git-ignored `Signing.local.xcconfig` for `DEVELOPMENT_TEAM`
- [x] swift-format config
- [x] GitHub Actions: lint, test and build on every PR, through the same `make` targets developers run
- [x] `SECURITY.md`, issue templates, Dependabot for Actions
- [ ] Private vulnerability reporting turned on in the repository settings
- [ ] **Spike: clipboard privacy on macOS 26.** Recent macOS versions can prompt the user when an app reads the pasteboard on its own. Measure what ClipVeil triggers, which `NSPasteboard` detection APIs can check content type without reading it, and what onboarding has to ask for.
- [ ] **Spike: Foundation Models.** Latency and quality of on-device entity extraction (names, code names) for Korean and English text, and the fallback when Apple Intelligence is off.
- [ ] **Spike: Secure Enclave wrap/unwrap.** Prototype the key-wrapping scheme from M4 end to end.
- [ ] **Spike: enforce "no network" with the App Sandbox.** Ship without the `com.apple.security.network.client` entitlement so macOS itself blocks connections. Check what that costs folder access (screenshots, project scans) and the CLI's XPC connection.

Done when: a fresh clone builds with one command, CI is green, and each spike has a short write-up in `docs/notes/`.

### M1: Detection engine (M)

Goal: a fast, well-tested engine that turns text into findings and back.

- [ ] `Detector` protocol: input text → findings (`range`, `kind`, `confidence`)
- [ ] Secret detectors: known key prefixes and formats (AWS, GitHub, Slack, Stripe, OpenAI, Anthropic, Google, JWT, PEM blocks), `KEY=value` assignments, high-entropy strings
- [ ] PII detectors: email, phone (KR + international), card numbers (Luhn), Korean RRN, IPv4/IPv6, internal hostnames
- [ ] Custom dictionary detector: user terms, case-insensitive, whole-word
- [ ] Optional `FoundationModelsDetector` behind an availability check
- [ ] Overlap resolution: when detectors disagree, the longest, highest-confidence finding wins
- [ ] `VeilSession`: deterministic mapping (same value → same placeholder), typed placeholders (`API_KEY_1`, `EMAIL_1`, `NAME_1`, `HOST_1`, `SECRET_1`), TTL and wipe
- [ ] Tolerant rehydration: match placeholders even when the AI changes case or punctuation around them
- [ ] Test corpus with expected findings; property test that `rehydrate(veil(x)) == x`
- [ ] Benchmark: 10k characters of mixed text

Done when: the round-trip property holds, the corpus passes, and the benchmark is fast enough to run on every clipboard change (target: under 20 ms without the LLM detector).

Notes:
- Korean RRNs issued since October 2020 no longer satisfy the legacy check digit. Validate by birth date and gender digit, and treat a valid checksum only as extra confidence.
- Test fixtures must not look like real tokens, or GitHub push protection will block the push. Build fixtures at test time or use documented example values.

### M2: Prompt Veil → v0.1 (M)

Goal: the headline feature, good enough to use daily, and the first public release.

- [ ] Clipboard monitor: poll `NSPasteboard.changeCount`, skip items marked `org.nspasteboard.ConcealedType` / `TransientType` (password managers)
- [ ] Global hotkeys: "Veil clipboard" and "Restore clipboard", with a small HUD ("3 secrets veiled")
- [ ] Auto-restore: when copied text contains placeholders from the current session, restore them (setting: ask / auto)
- [ ] Per-app rules: auto-veil when an AI app (ChatGPT, Claude, …) or a chosen browser is frontmost
- [ ] Menu bar: current session's mappings (values hidden until revealed), "Wipe session"
- [ ] Onboarding: what ClipVeil does, which permissions it needs and why
- [ ] "Check for new versions" in the About pane: opens the GitHub Releases page in the user's browser, so ClipVeil itself still makes no connection
- [ ] Release pipeline: archive → Developer ID signing → notarize → staple → DMG → GitHub Release → bump the Homebrew tap
- [ ] Demo GIF in the README

Done when: v0.1 installs with `brew install --cask torch-ray/tap/clipveil` and the copy → AI → copy back loop works end to end.

Open question: should "Paste veiled" (veil + synthetic ⌘V in one keystroke) exist? It needs the Accessibility permission. Start without it.

### M3: Shot Veil → v0.2 (M)

Goal: screenshots with sensitive data get caught before they're shared.

- [ ] Watch the screenshot folder (read from `com.apple.screencapture` settings) and clipboard images
- [ ] OCR with Vision `RecognizeTextRequest` (Korean + English), mapping word boxes to image coordinates
- [ ] Run OCR text through `ClipVeilCore`, map findings back to boxes
- [ ] Redaction editor: findings preselected, toggle boxes, draw extra boxes, styles: solid (default) / pixelate
- [ ] Export: copy or save, metadata stripped; optionally replace the original file
- [ ] QR detection with `DetectBarcodesRequest`, handed to Link Guard once M5 lands

Done when: taking a screenshot of a page with an email and a phone number gives a one-click redacted copy within about a second.

### M4: Env Vault + CLI → v0.3 (L)

Goal: plaintext secrets on disk move behind Touch ID without breaking dev workflows.

- [ ] Vault format: secrets encrypted with a random AES-256-GCM data key; the data key wrapped by a Secure Enclave P-256 key (ECDH with an ephemeral key + HKDF), access control `.privateKeyUsage` + `.userPresence`
- [ ] Scanner: find `.env*`, `*.pem`, unencrypted SSH private keys, tokens in `.npmrc` / `.netrc` in user-chosen folders
- [ ] Import flow: pick secrets → vault → replace `.env` with a stub that points to the vault, with a backup
- [ ] XPC listener in the app (`SMAppService` login item); `NSXPCConnection.setCodeSigningRequirement` to accept only the signed `clipveil` binary
- [ ] CLI (swift-argument-parser): `run -- <cmd>`, `list`, `add`, `scan [--staged]`
- [ ] Short Touch ID reuse window so `clipveil run` doesn't prompt every few seconds
- [ ] Git pre-commit hook recipe using `clipveil scan --staged`

Done when: `clipveil run -- npm run dev` works after Touch ID, and the plaintext `.env` is gone from disk.

Stretch: an `ssh-agent` backed by Secure Enclave keys. Prior art exists (Secretive), so only do it if it adds something.

### M5: Link Guard → v0.4 (M)

Goal: lookalike and trick links get flagged before they're opened.

- [ ] URL analysis in `ClipVeilCore`: registrable domain via the Public Suffix List, Damerau-Levenshtein against a protected-domain list (global top sites + Korean banks, portals and payment services + user additions), Unicode confusable skeletons (UTS #39), punycode display, brand-in-subdomain, `user@host`, IP-literal hosts, shorteners, open-redirect parameters
- [ ] Clipboard: check URLs as they're copied, with a quiet badge for clean links and a notification for risky ones
- [ ] QR codes from screenshots and images (via Shot Veil)
- [ ] Safari Web Extension: check before navigation, show an interstitial page for risky links
- [ ] Short links, without following them: ones that only ever lead to one service are labelled with it (`youtu.be` → "YouTube link"), ones anyone can create (`bit.ly`) say "destination unknown"
- [ ] Target URLs inside redirect parameters (`?url=`, `?redirect=`) extracted and checked too
- [ ] `THIRD_PARTY_NOTICES.md` for bundled data (Public Suffix List is MPL-2.0, Unicode data has its own license, check any top-sites list)

Done when: `paypa1.com`, `аpple.com` (Cyrillic а) and `paypal.com.secure-login.xyz` all get flagged, and the top 1,000 legitimate sites don't.

Open question: the best interception point in Safari (content-script click handling vs. `webNavigation` events). Decide with a spike at the start of M5.

### M6: v1.0 (M)

- [ ] `docs/ARCHITECTURE.md` and `docs/THREAT_MODEL.md` (what ClipVeil protects against, and what it doesn't)
- [ ] Full Korean and English localization
- [ ] Accessibility pass (VoiceOver, keyboard-only)
- [ ] Performance and memory pass; clipboard polling cost measured
- [ ] Detection precision and recall published from the test corpus
- [ ] Update story: new versions only through Homebrew and GitHub Releases; the app links to them (M2) but never checks by itself

### M7: iPhone companion (L)

- [ ] Share `ClipVeilCore` with an iOS app target
- [ ] Camera QR scanner (VisionKit `DataScannerViewController`) → Link Guard
- [ ] Share sheet extension: "Check link" and "Redact image"
- [ ] Safari extension on iOS

## Risks

| Risk | Mitigation |
| --- | --- |
| macOS clipboard privacy prompts make clipboard features feel noisy | M0 spike; use type-detection APIs before reading; clear onboarding |
| AI models rewrite or drop placeholders | Tolerant rehydration; placeholder format tested against real chats |
| False positives annoy users (e.g. hashes flagged as keys) | Confidence thresholds, per-detector toggles, "never mask this" list |
| Safari already warns about known phishing sites | Position Link Guard on what blocklists miss: fresh lookalikes, QR codes and clipboard links, all offline |
| Short links can't be resolved without the network | Label the ones tied to one service, show "destination unknown" for the rest, and leave the decision to the user |
| Bundled lists (Public Suffix List, protected domains) go stale | Refresh them with every app release |
| Secure Enclave keys are lost with the Mac | Optional encrypted export protected by a passphrase; make this clear in the UI |
| Foundation Models unavailable (Intel Mac, Apple Intelligence off) | Rules-only mode is the baseline; the LLM only adds findings |

## Showcase

Since ClipVeil is a portfolio project, each milestone should also leave something to show:

- A demo GIF or short video in the README
- A design note in `docs/notes/` (for example: why blur isn't redaction, how the vault wraps keys with the Secure Enclave)
- Numbers: test count, detection precision/recall, latency
- Optionally a blog post per milestone, linked from the README
