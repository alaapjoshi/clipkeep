<p align="center"><img src="docs/images/banner.png" alt="Clipkeep, a clipboard history app for the macOS menu bar"></p>

Clipkeep keeps your last 50 unique text copies in the macOS menu bar so you can find and reuse them while you work.

![Swift](https://img.shields.io/badge/Swift-F05138?style=flat&logo=swift&logoColor=white) ![AppKit](https://img.shields.io/badge/AppKit-macOS-000000?style=flat&logo=apple&logoColor=white) ![License](https://img.shields.io/badge/license-MIT-blue?style=flat)

## Highlights

- Keeps up to **50 unique text entries**, newest first. Click an entry or press **1–9** while the menu is open to copy it again.
- Runs as a menu-bar app in **109 lines of Swift**, with no Dock icon or third-party dependencies.
- Checks **5 history rules** in its self-test: ordering, duplicate handling, capacity, blank input, and clearing.
- Skips copies marked concealed or transient and saves history across launches. Choose **Clear history** to clear the list and remove the saved file.

## Gallery

<table>
  <tr>
    <td width="50%"><img src="docs/images/gallery-1.png" alt="Flow diagram showing pasteboard polling, copy filtering, history updates, and JSON storage" /><br /><sub>How Clipkeep processes a copy and saves it to disk</sub></td>
    <td width="50%"><img src="docs/images/gallery-2.png" alt="Terminal showing make test and the documented output selftest ok" /><br /><sub>The documented result of the history self-test</sub></td>
  </tr>
</table>

## How it works

Clipkeep checks for pasteboard changes every 0.5 seconds. The history model ignores blank text, moves repeats to the top, and drops the oldest entry at capacity. The app writes history to JSON with an atomic write and reloads it on launch.

```mermaid
flowchart LR
    P[NSPasteboard] -->|poll every 0.5s| A[App]
    A -->|filter and add text| H[History]
    H -->|save| F[(history.json)]
    F -->|load on launch| H
    H -->|show entries| M[Menu bar]
    M -->|copy selected entry| P
```

## Run it

On macOS, install the Xcode Command Line Tools with `xcode-select --install` if needed.

```bash
git clone https://github.com/alaapjoshi/clipkeep.git
cd clipkeep
make run
```

Click the clipboard icon in the menu bar, select an entry, then press **⌘V** in the app where you want to paste it.

| Command | Result |
| --- | --- |
| `make install` | Builds and ad-hoc signs `.build/Clipkeep.app` |
| `make test` | Runs the history self-test, which prints `selftest ok` on success |
| `make lint` | Type-checks the Swift sources |

## Stack

- **Swift and AppKit** for the menu bar and pasteboard
- **Foundation and Codable** for local JSON storage
- **Make, swiftc, and codesign** for the build

## Notes

- Clipkeep records plain text only. It has no search or global hotkey.
- History is stored unencrypted at `~/Library/Application Support/Clipkeep/history.json`. Sensitive text can be saved if the source app leaves it unmarked.

## Author and license

**Alaap Joshi** · [GitHub](https://github.com/alaapjoshi) · [LinkedIn](https://linkedin.com/in/alaapjoshi)

MIT · [LICENSE](LICENSE)
