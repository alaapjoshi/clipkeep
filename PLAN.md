# Plan: Clipkeep

**What:** free, tiny clipboard-history app for the macOS menu bar (the idea behind Maccy / Paste, rewritten from scratch).
**For:** anyone who copies text a lot and wants the last 50 items back with one click.
**Stack:** Swift + AppKit, no dependencies, built with plain `swiftc` (no Xcode project).

## Milestones
1. History logic (dedupe, move-to-top, cap) with self-test
2. Menu-bar UI that polls the pasteboard and re-copies a clicked item
3. Persistence + skip password-manager (concealed) copies
4. README, Makefile, LICENSE

## Out of scope
Images/files, global hotkey popup, sync, search, paste-into-app (needs Accessibility permission).
