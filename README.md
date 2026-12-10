# Clipkeep

> A small clipboard-history app for the macOS menu bar, for anyone who copies text a lot and wants their last 50 copies back with one click.

![Swift](https://img.shields.io/badge/Swift-F05138?style=flat&logo=swift&logoColor=white) ![AppKit](https://img.shields.io/badge/AppKit-macOS%2013%2B-000000?style=flat&logo=apple&logoColor=white) ![License](https://img.shields.io/badge/license-MIT-blue?style=flat)

## About
macOS only remembers the last thing you copied. Clipkeep sits in the menu bar, records copied text, and lets you copy any of your last 50 items again. The idea comes from tools like Maccy and Paste; this is a from-scratch rewrite in about 100 lines of Swift, with no dependencies and no Xcode project. It builds with plain `swiftc` and a Makefile, and skips copies that password managers mark as secret.

## Features
- Records copied text, newest first, with no duplicates and a cap of 50 items.
- Lets you click an item, or press 1-9 while the menu is open, to copy it again.
- Skips copies marked as concealed or transient (`org.nspasteboard.ConcealedType` / `TransientType`), which password managers use for secrets.
- Saves history to `~/Library/Application Support/Clipkeep/history.json` so it survives restarts.
- Clears all history and deletes the file with one menu item.
- Runs as a menu-bar-only app with no Dock icon.

## Tech Stack
| Layer | Technology |
|---|---|
| Frontend | AppKit (`NSStatusItem`, `NSMenu`) |
| Backend | Swift, `NSPasteboard` polling |
| Database | JSON file in Application Support (`Codable`) |
| Tools | `swiftc`, Make, `codesign` (ad-hoc) |

## Getting Started

### Prerequisites
- macOS 13+
- Xcode command line tools (`xcode-select --install`)

### Installation
~~~bash
git clone https://github.com/alaapjoshi/clipkeep.git
cd clipkeep
make install   # builds .build/Clipkeep.app and ad-hoc signs it
~~~

### Usage
~~~bash
make run       # builds and launches the app
make test      # runs the History self-test
make lint      # type-checks the sources
~~~

After `make run`, a clipboard icon appears in the menu bar. Copy some text, then click the icon to see your history. Click an item (or press its number) to put it back on the clipboard, then press Cmd+V as usual.

`make test` prints:
~~~text
selftest ok
~~~

The build is ad-hoc signed, so the first launch may need right-click, Open.

Limits: text only (no images or files), no global hotkey or search, and history is stored unencrypted on disk. Secrets copied from apps that don't mark them as concealed (for example a password in a plain text field) will be saved. Tested on the author's Mac only.

## Project Structure
~~~text
clipkeep/
  Sources/
    History.swift   # ordered, deduplicated, capped history model
    main.swift      # menu-bar app, pasteboard polling, persistence, self-test
  Makefile          # install, run, test, lint targets
  PLAN.md           # scope and milestones
  LICENSE
~~~

## How It Works
A 0.5-second timer checks `NSPasteboard.changeCount`. When it changes, the app reads the pasteboard types, skips the copy if it is marked concealed or transient, and otherwise adds the text to a `History` struct. `History` ignores blank text, moves repeats to the top, and drops the oldest item past 50. After each change the history is written atomically to a JSON file. The menu is rebuilt each time it opens, showing the first line of each item (trimmed to 60 characters). Picking an item writes it back to the pasteboard, which moves it to the top.

~~~mermaid
flowchart LR
    P[NSPasteboard] -->|poll every 0.5s| A[App]
    A -->|add text| H[History]
    H -->|encode| F[(history.json)]
    F -->|load on launch| H
    H -->|items| M[Menu-bar menu]
    M -->|pick item| P
~~~

## Future Improvements
- Add a global hotkey to open the history without the mouse.
- Add search for long histories.
- Support images and files, not just text.
- Paste directly into the active app (needs Accessibility permission).

## Author
**Alaap Joshi** - Computer Science + Data Science, Rutgers University-New Brunswick
[GitHub](https://github.com/alaapjoshi) | [LinkedIn](https://linkedin.com/in/alaapjoshi)

## License
MIT. See [LICENSE](LICENSE).
