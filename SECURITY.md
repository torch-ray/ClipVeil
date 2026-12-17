# Security Policy

ClipVeil handles secrets, so security reports are taken seriously and handled before anything else.

## Reporting a vulnerability

Please **don't open a public issue**. Report it privately through GitHub instead:
**Security** tab → **Report a vulnerability**, or [this link](https://github.com/torch-ray/ClipVeil/security/advisories/new).

Include what you can of:

- What the problem is and what an attacker could do with it
- Steps to reproduce, or a proof of concept
- The ClipVeil version (or commit) and macOS version

ClipVeil is maintained by one person, so this is best effort, but you can expect:

- An acknowledgement within 7 days
- A fix or a plan within 30 days for confirmed issues
- Credit in the release notes, unless you'd rather stay anonymous

## What counts

Anything that breaks one of ClipVeil's promises, for example:

- Masked data reaching the clipboard, a file or a log in plaintext when it shouldn't
- Originals leaking from a Prompt Veil session after it's wiped
- Redacted areas in a Shot Veil export being recoverable
- Weaknesses in Env Vault's key handling, or a way to get secrets out without Touch ID
- The `clipveil` CLI's XPC connection accepting a client it shouldn't
- **Any network connection made by ClipVeil.** It promises to make none.

Detection misses (a secret format ClipVeil doesn't catch, a lookalike domain it doesn't flag) are welcome too, but they aren't vulnerabilities: please open a regular issue for those.

## Supported versions

ClipVeil is pre-1.0. Only the latest release gets security fixes.
