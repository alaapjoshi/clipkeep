import AppKit

final class ClipkeepApp: NSObject, NSApplicationDelegate, NSMenuDelegate {
  private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
  private let menu = NSMenu()
  private let pasteboard = NSPasteboard.general
  private var lastChangeCount = NSPasteboard.general.changeCount
  private var history = HistoryStore.load()

  // Password managers use these types to mark clipboard contents that should be skipped.
  private static let ignoredPasteboardTypes: [NSPasteboard.PasteboardType] = [
    .init("org.nspasteboard.ConcealedType"),
    .init("org.nspasteboard.TransientType"),
  ]

  func applicationDidFinishLaunching(_ notification: Notification) {
    statusItem.button?.image = MenuAppearance.icon("doc.on.clipboard", description: "Clipkeep")
    menu.delegate = self
    statusItem.menu = menu
    Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
      self?.pollPasteboard()
    }
  }

  private func pollPasteboard() {
    let changeCount = pasteboard.changeCount
    guard changeCount != lastChangeCount else { return }
    lastChangeCount = changeCount

    let types = pasteboard.types ?? []
    guard !types.contains(where: Self.ignoredPasteboardTypes.contains),
          let text = pasteboard.string(forType: .string) else {
      return
    }

    history.add(text)
    HistoryStore.save(history)
  }

  func menuNeedsUpdate(_ menu: NSMenu) {
    menu.removeAllItems()
    if history.items.isEmpty {
      menu.addItem(withTitle: "Nothing copied yet", action: nil, keyEquivalent: "")
    }

    for (index, text) in history.items.enumerated() {
      let item = NSMenuItem(
        title: MenuAppearance.preview(of: text),
        action: #selector(copyItem(_:)),
        keyEquivalent: MenuAppearance.shortcut(for: index)
      )
      item.keyEquivalentModifierMask = []
      item.target = self
      item.tag = index
      menu.addItem(item)
    }

    menu.addItem(.separator())
    let clear = menu.addItem(
      withTitle: "Clear history",
      action: #selector(clearHistory),
      keyEquivalent: ""
    )
    clear.target = self
    clear.image = MenuAppearance.icon("trash")

    let quit = menu.addItem(
      withTitle: "Quit Clipkeep",
      action: #selector(NSApplication.terminate(_:)),
      keyEquivalent: "q"
    )
    quit.image = MenuAppearance.icon("power")
  }

  @objc private func copyItem(_ sender: NSMenuItem) {
    let text = history.items[sender.tag]
    pasteboard.clearContents()
    pasteboard.setString(text, forType: .string)
    pollPasteboard()
  }

  @objc private func clearHistory() {
    history.clear()
    HistoryStore.remove()
  }
}
