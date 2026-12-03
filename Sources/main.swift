import AppKit

/// Menu-bar app: polls the pasteboard, keeps a History, re-copies the item you click.
final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    let pasteboard = NSPasteboard.general
    var lastChange = NSPasteboard.general.changeCount
    var history = App.loadHistory()

    // Password managers mark secrets with these types; never record them.
    static let secretTypes = ["org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType"]

    static var file: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Clipkeep")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("history.json")
    }

    static func loadHistory() -> History {
        (try? JSONDecoder().decode(History.self, from: Data(contentsOf: file))) ?? History()
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        status.button?.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipkeep")
        menu.delegate = self
        status.menu = menu
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in self?.poll() }
    }

    func poll() {
        guard pasteboard.changeCount != lastChange else { return }
        lastChange = pasteboard.changeCount
        let types = (pasteboard.types ?? []).map(\.rawValue)
        guard !types.contains(where: App.secretTypes.contains),
              let text = pasteboard.string(forType: .string) else { return }
        history.add(text)
        if let data = try? JSONEncoder().encode(history) { try? data.write(to: App.file, options: Data.WritingOptions.atomic) }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if history.items.isEmpty { menu.addItem(withTitle: "Nothing copied yet", action: nil, keyEquivalent: "") }
        for (i, text) in history.items.enumerated() {
            let one = text.split(whereSeparator: { $0.isNewline }).first.map(String.init) ?? text
            let title = one.count > 60 ? String(one.prefix(60)) + "…" : one
            let item = NSMenuItem(title: title, action: #selector(pick(_:)), keyEquivalent: i < 9 ? "\(i + 1)" : "")
            item.keyEquivalentModifierMask = []
            item.target = self
            item.tag = i
            menu.addItem(item)
        }
        menu.addItem(.separator())
        let clear = menu.addItem(withTitle: "Clear history", action: #selector(clearAll), keyEquivalent: "")
        clear.target = self
        menu.addItem(withTitle: "Quit Clipkeep", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }

    @objc func pick(_ sender: NSMenuItem) {
        let text = history.items[sender.tag]
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        poll()  // moves it to the top
    }

    @objc func clearAll() {
        history.clear()
        try? FileManager.default.removeItem(at: App.file)
    }
}

/// `clipkeep --selftest` checks the History rules and exits 0 on success.
func selfTest() {
    var h = History(limit: 3)
    ["a", "b", "c"].forEach { h.add($0) }
    assert(h.items == ["c", "b", "a"], "newest first")
    h.add("a"); assert(h.items == ["a", "c", "b"], "repeat moves to top")
    h.add("d"); assert(h.items == ["d", "a", "c"], "cap drops oldest")
    h.add("   \n"); assert(h.items.count == 3, "blank ignored")
    h.clear(); assert(h.items.isEmpty, "clear")
    print("selftest ok")
}

if CommandLine.arguments.contains("--selftest") { selfTest(); exit(0) }
let app = NSApplication.shared
app.setActivationPolicy(.accessory)  // menu-bar only, no Dock icon
let delegate = App()
app.delegate = delegate
app.run()
