# Clipkeep

A free, tiny clipboard-history app that lives in your Mac's menu bar. Copy as usual, then click the menu-bar icon (or press 1-9) to get any of your last 50 copies back.

The idea comes from popular tools like Maccy and Paste. This is a from-scratch rewrite of the behavior, about 100 lines of Swift, with no dependencies and no Xcode project.

## Try it

```sh
make run      # builds .build/Clipkeep.app and launches it
make test     # History rules self-test
make lint     # type-check
```

Needs macOS 13+ and the Xcode command line tools (`xcode-select --install`).

## What it does

- Records copied text, newest first, no duplicates, max 50 items
- Click an item (or press 1-9 while the menu is open) to copy it again
- Skips copies that password managers mark as concealed or transient
- Saves history to `~/Library/Application Support/Clipkeep/history.json`; "Clear history" deletes it

## Limits

- Text only: images and files are not recorded
- No global hotkey or search; open it from the menu bar
- It copies the item back to the clipboard; you still press Cmd+V yourself
- History is stored unencrypted on disk. Copies from apps that don't mark secrets (e.g. a password typed into a plain text field) will be saved
- Tested on the author's Mac only; the build is ad-hoc signed, so first launch may need right-click, Open

## License

MIT
